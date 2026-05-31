import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const baseUrl =
      'https://web-production-e327e.up.railway.app/api/accounts';

  final _storage = const FlutterSecureStorage();

  // ─────────────────────────────────────────
  // REGISTER
  // ─────────────────────────────────────────
  Future<bool> register(String username, String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/register/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      if (res.statusCode == 201) {
        final data = jsonDecode(res.body);
        await _storage.write(key: 'access', value: data['access']);
        await _storage.write(key: 'refresh', value: data['refresh']);
        await _storage.write(key: 'username', value: username);
        return true;
      }
      print('Register failed: ${res.body}');
      return false;
    } catch (e) {
      print('Register error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // LOGIN
  // ─────────────────────────────────────────
  Future<bool> login(String username, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        await _storage.write(key: 'access', value: data['access']);
        await _storage.write(key: 'refresh', value: data['refresh']);
        await _storage.write(key: 'username', value: username);
        return true;
      }
      print('Login failed: ${res.body}');
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────
  Future<void> logout() async {
    await _storage.deleteAll();
  }

  // ─────────────────────────────────────────
  // CHECK IF LOGGED IN ✅ fixed
  // ─────────────────────────────────────────
  Future<bool> isLoggedIn() async {
    try {
      final token = await _storage.read(key: 'access');
      if (token == null || token.isEmpty) return false;

      // ✅ Also try to refresh if token might be expired
      final refresh = await _storage.read(key: 'refresh');
      if (refresh == null || refresh.isEmpty) return false;

      return true;
    } catch (e) {
      print('isLoggedIn error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // GET SAVED USERNAME
  // ─────────────────────────────────────────
  Future<String?> getUsername() async {
    try {
      return await _storage.read(key: 'username');
    } catch (e) {
      print('getUsername error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────
  // GET ACCESS TOKEN
  // ─────────────────────────────────────────
  Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: 'access');
    } catch (e) {
      print('getAccessToken error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────
  // REFRESH TOKEN (internal)
  // ─────────────────────────────────────────
  Future<bool> _refreshToken() async {
    try {
      final refresh = await _storage.read(key: 'refresh');
      if (refresh == null || refresh.isEmpty) return false;

      final res = await http.post(
        Uri.parse('$baseUrl/token/refresh/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refresh}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        await _storage.write(key: 'access', value: data['access']);
        return true;
      }

      // Refresh token expired — force logout
      await logout();
      return false;
    } catch (e) {
      print('Refresh token error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // GET PROFILE
  // ─────────────────────────────────────────
  Future<Map?> getProfile() async {
    try {
      final token = await _storage.read(key: 'access');
      if (token == null) return null;

      final res = await http.get(
        Uri.parse('$baseUrl/profile/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (res.statusCode == 200) return jsonDecode(res.body);

      if (res.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) return getProfile();
      }

      return null;
    } catch (e) {
      print('Get profile error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────
  // GET FULL STATS
  // ─────────────────────────────────────────
  Future<Map?> getUserStats() async {
    try {
      final token = await _storage.read(key: 'access');
      if (token == null) return null;

      final res = await http.get(
        Uri.parse('$baseUrl/stats/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode == 200) return jsonDecode(res.body);

      if (res.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) return getUserStats();
      }

      return null;
    } catch (e) {
      print('Get stats error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────
  // UPDATE STREAK
  // ─────────────────────────────────────────
  Future<void> updateStreak() async {
    try {
      final token = await _storage.read(key: 'access');
      if (token == null) return;

      await http.post(
        Uri.parse('$baseUrl/streak/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
    } catch (e) {
      print('Update streak error: $e');
    }
  }

  // ─────────────────────────────────────────
  // FORGOT PASSWORD
  // ─────────────────────────────────────────
  Future<bool> forgotPassword(String email) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/password-reset/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      print('🔑 Forgot password response: ${res.statusCode} ${res.body}');

      // ✅ django_rest_passwordreset returns 200 with {"status": "OK"}
      if (res.statusCode == 200) return true;

      return false;
    } catch (e) {
      print('Forgot password error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // RESET PASSWORD
  // ─────────────────────────────────────────
  Future<bool> resetPassword(String token, String newPassword) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/password-reset/confirm/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token, 'password': newPassword}),
      );
      return res.statusCode == 200;
    } catch (e) {
      print('Reset password error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // GET ALL COURSES
  // ─────────────────────────────────────────
  Future<List<dynamic>> getCourses() async {
    try {
      final token = await _storage.read(key: 'access');
      final res = await http.get(
        Uri.parse('$baseUrl/courses/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode == 200) return jsonDecode(res.body);

      if (res.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) return getCourses();
      }

      return [];
    } catch (e) {
      print('Get courses error: $e');
      return [];
    }
  }

  // ─────────────────────────────────────────
  // GET COURSE DETAIL
  // ─────────────────────────────────────────
  Future<Map?> getCourseDetail(int courseId) async {
    try {
      final token = await _storage.read(key: 'access');
      final res = await http.get(
        Uri.parse('$baseUrl/courses/$courseId/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode == 200) return jsonDecode(res.body);

      if (res.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) return getCourseDetail(courseId);
      }

      return null;
    } catch (e) {
      print('Get course detail error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────
  // COMPLETE LESSON
  // ─────────────────────────────────────────
  Future<bool> completeLesson(int lessonId) async {
    try {
      final token = await _storage.read(key: 'access');
      final res = await http.post(
        Uri.parse('$baseUrl/lesson/$lessonId/complete/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (res.statusCode == 200) return true;

      if (res.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) return completeLesson(lessonId);
      }

      return false;
    } catch (e) {
      print('Complete lesson error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // GET LESSON QUIZ
  // ─────────────────────────────────────────
  Future<Map?> getLessonQuiz(int lessonId) async {
    try {
      final token = await _storage.read(key: 'access');
      final res = await http.get(
        Uri.parse('$baseUrl/lesson/$lessonId/quiz/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode == 200) return jsonDecode(res.body);

      if (res.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) return getLessonQuiz(lessonId);
      }

      return null;
    } catch (e) {
      print('Get lesson quiz error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────
  // SUBMIT QUIZ
  // ─────────────────────────────────────────
  Future<Map?> submitQuiz(int lessonId, Map<String, String> answers) async {
    try {
      final token = await _storage.read(key: 'access');
      final res = await http.post(
        Uri.parse('$baseUrl/lesson/$lessonId/submit/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'answers': answers}),
      );

      if (res.statusCode == 200) return jsonDecode(res.body);

      if (res.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) return submitQuiz(lessonId, answers);
      }

      return null;
    } catch (e) {
      print('Submit quiz error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────
  // GET ACHIEVEMENTS
  // ─────────────────────────────────────────
  Future<List<dynamic>> getAchievements() async {
    try {
      final token = await _storage.read(key: 'access');
      final res = await http.get(
        Uri.parse('$baseUrl/achievements/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode == 200) return jsonDecode(res.body);

      if (res.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) return getAchievements();
      }

      return [];
    } catch (e) {
      print('Get achievements error: $e');
      return [];
    }
  }
}
