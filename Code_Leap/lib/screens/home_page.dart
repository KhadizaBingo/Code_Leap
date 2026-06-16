import 'dart:convert';

import 'package:code_leap/screens/learning_page.dart';
import 'package:code_leap/screens/resume_page.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:code_leap/screens/login_page.dart';
import 'package:code_leap/screens/auth_service.dart';
import 'package:code_leap/screens/quiz_screen.dart';
import 'package:code_leap/screens/profile_page.dart';
import 'package:code_leap/screens/achievements_page.dart';
import 'package:code_leap/screens/daily_reminder_page.dart';

class HomePage extends StatefulWidget {
  final String username;
  final String? recommendedLanguage; // ✅ Added

  const HomePage({
    super.key,
    required this.username,
    this.recommendedLanguage, // ✅ Added
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String _username = '';
  String _level = 'beginner';
  int _xp = 0;
  int _streak = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initPage();
  }

  Future<void> _initPage() async {
    await _authService.updateStreak();
    await _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    try {
      final profile = await _authService.getProfile();
      print('🔥 Profile from Django: $profile');
      if (profile != null && mounted) {
        setState(() {
          _username = profile['username'] ?? widget.username;
          _level = profile['level'] ?? 'beginner';
          _xp = profile['xp'] ?? 0;
          _streak = profile['streak'] ?? 0;
          _isLoading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            _username = widget.username;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('❌ Error loading profile: $e');
      if (mounted) {
        setState(() {
          _username = widget.username;
          _isLoading = false;
        });
      }
    }
  }

  Future<bool> _refreshToken() async {
    try {
      final refresh = await _storage.read(key: 'refresh');
      if (refresh == null || refresh.isEmpty) return false;

      final res = await http.post(
        Uri.parse('${AuthService.baseUrl}/token/refresh/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refresh}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        await _storage.write(key: 'access', value: data['access']);
        return true;
      }

      await _authService.logout();
      return false;
    } catch (e) {
      print('Refresh token error: $e');
      return false;
    }
  }

  Future<Map?> getResumeData() async {
    try {
      final token = await _storage.read(key: 'access');
      final res = await http.get(
        Uri.parse('${AuthService.baseUrl}/resume/'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) return jsonDecode(res.body);
      if (res.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) return getResumeData();
      }
      return null;
    } catch (e) {
      print('Get resume data error: $e');
      return null;
    }
  }

  double get _progressValue {
    if (_level == 'advanced') return 1.0;
    if (_level == 'intermediate') return ((_xp - 200) / 300).clamp(0.0, 1.0);
    return (_xp / 200).clamp(0.0, 1.0);
  }

  int get _xpForNextLevel {
    if (_level == 'advanced') return 500;
    if (_level == 'intermediate') return 500;
    return 200;
  }

  Color get _levelColor {
    if (_level == 'advanced') return Colors.purple;
    if (_level == 'intermediate') return Colors.blue;
    return Colors.green;
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _authService.logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              }
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB7D46D), Color(0xFF2B2200)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopBar(),
                      const SizedBox(height: 20),
                      _buildWelcomeHeader(),
                      const SizedBox(height: 20),
                      _buildProgressCard(),
                      const SizedBox(height: 20),
                      const SizedBox(height: 10),
                      Expanded(child: _buildFeatureList()),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfilePage()),
            ).then((_) => _loadUserData());
          },
          child: Image.asset(
            "assets/logo.png",
            height: 55,
            width: 55,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: const Color(0xFFB7D46D),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.code, color: Colors.white, size: 28),
            ),
          ),
        ),

        const Spacer(),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.95),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.local_fire_department,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                '$_streak',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 10),

        ElevatedButton(
          onPressed: _handleLogout,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          child: const Text("Logout", style: TextStyle(color: Colors.black)),
        ),
      ],
    );
  }

  Widget _buildWelcomeHeader() {
    String levelDisplay = _level.isNotEmpty
        ? _level[0].toUpperCase() + _level.substring(1)
        : 'Beginner';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Welcome, $_username! ",
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Icon(Icons.bar_chart, color: Colors.black54, size: 16),
            const SizedBox(width: 4),
            Text(
              "Current Level: $levelDisplay",
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Your Progress",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _levelColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _level.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            _xp == 0
                ? "Complete lessons to earn XP!"
                : "Keep going, you're doing great!",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Experience",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              Text(
                "$_xp / $_xpForNextLevel XP",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _progressValue,
              backgroundColor: Colors.grey[200],
              color: _levelColor,
              minHeight: 10,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            _level == 'advanced'
                ? "🏆 You've reached the highest level!"
                : _level == 'intermediate'
                ? "⚡ ${_xpForNextLevel - _xp} XP to reach Advanced"
                : "🚀 ${_xpForNextLevel - _xp} XP to reach Intermediate",
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureList() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        // ▶️ Resume Learning
        FeatureTile(
          icon: Icons.play_circle_fill,
          title: "Resume Learning",
          subtitle: "Resume where you left off",
          iconColor: Colors.red,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ResumePage()),
          ).then((_) => _loadUserData()),
        ),

        // ✅ Start Learning — forwards recommendedLanguage
        FeatureTile(
          icon: Icons.menu_book,
          title: "Start Learning",
          subtitle: "Choose your language ",
          iconColor: Colors.green,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LearningPage(
                recommendedLanguage: widget.recommendedLanguage, // ✅ forwarded
              ),
            ),
          ).then((_) => _loadUserData()),
        ),

        FeatureTile(
          icon: Icons.flash_on,
          title: "Quick Quiz",
          subtitle: "Test your knowledge for bonus XP",
          iconColor: Colors.orange,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const QuizScreen()),
          ).then((_) => _loadUserData()),
        ),
        FeatureTile(
          icon: Icons.emoji_events,
          title: "Achievements",
          subtitle: "View your earned badges",
          iconColor: Colors.blue,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AchievementsPage()),
          ).then((_) => _loadUserData()),
        ),
        FeatureTile(
          icon: Icons.access_time,
          title: "Daily Reminder",
          subtitle: "Set your learning schedule",
          iconColor: Colors.purple,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const DailyReminderPage()),
          ),
        ),
      ],
    );
  }
}

class FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final VoidCallback? onTap;

  const FeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: iconColor.withOpacity(0.1),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}
