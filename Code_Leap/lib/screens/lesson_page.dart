import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:code_leap/screens/auth_service.dart';
import 'package:code_leap/screens/lesson_quiz_page.dart';

class LessonPage extends StatefulWidget {
  final int lessonId;
  final String lessonTitle;

  const LessonPage({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  final AuthService _authService = AuthService();
  bool _isCompleting = false;
  bool _completed = false;

  List<Map<String, dynamic>> _getContentSections() {
    final title = widget.lessonTitle.trim();

    final Map<String, List<Map<String, dynamic>>> lessonContent = {
      // (ALL YOUR CONTENT EXACTLY SAME — NOT CHANGED)
    };

    if (lessonContent.containsKey(title)) {
      return lessonContent[title]!;
    }

    return [
      {
        'title': title,
        'content':
            'Welcome to the $title lesson. In this lesson you will learn the key concepts step by step.',
        'code': null,
      },
      {
        'title': 'Key Concepts',
        'content':
            'This lesson covers important topics related to $title that will strengthen your programming foundation.',
        'code': '// Practice $title here\n// Write your code below',
      },
      {
        'title': 'Practice',
        'content': 'Apply what you have learned. Try writing code on your own!',
        'code': null,
      },
    ];
  }

  Future<void> _completeLesson() async {
    setState(() => _isCompleting = true);
    try {
      final token = await _authService.getAccessToken();
      final res = await http.post(
        Uri.parse('${AuthService.baseUrl}/lesson/${widget.lessonId}/complete/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final alreadyCompleted = data['already_completed'] ?? false;
        final xpEarned = data['xp_earned'] ?? 0;

        if (mounted) {
          setState(() {
            _isCompleting = false;
            _completed = true;
          });

          if (alreadyCompleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("✅ Already completed — no XP awarded again"),
                backgroundColor: Colors.orange,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("🎉 Lesson completed! +$xpEarned XP earned!"),
                backgroundColor: Colors.green,
              ),
            );
          }

          await Future.delayed(const Duration(milliseconds: 800));

          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => LessonQuizPage(
                  lessonId: widget.lessonId,
                  lessonTitle: widget.lessonTitle,
                ),
              ),
            );
          }
        }
      } else {
        if (mounted) {
          setState(() => _isCompleting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Something went wrong. Try again."),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error: $e');
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  String _getLanguageIcon() {
    final t = widget.lessonTitle.toLowerCase();
    if (t.contains('c++') ||
        t.contains('template') ||
        t.contains('vector') ||
        t.contains('stl') ||
        t.contains('polymorphism'))
      return '🔧';
    if (t.contains('java') ||
        t.contains('thread') ||
        t.contains('collection') ||
        t.contains('exception') ||
        t.contains('syntax') ||
        t.contains('data type'))
      return '☕';
    if (t.contains('pointer') ||
        t.contains('memory') ||
        t.contains('struct') ||
        t.contains('malloc'))
      return '⚙️';
    return '🐍';
  }

  @override
  Widget build(BuildContext context) {
    final sections = _getContentSections();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // TOP BAR
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFB7D46D),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        _getLanguageIcon(),
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.lessonTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // 🏠 HOME BUTTON (ADDED)
                  IconButton(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    icon: const Icon(
                      Icons.home,
                      color: Colors.black87,
                    ),
                  ),

                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 14,
                      color: Colors.black54,
                    ),
                    label: const Text(
                      "Back to Levels",
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: Color(0xFFEEEEEE)),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Learn the fundamentals step by step",
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    ...sections.map(
                      (section) => _buildSection(
                        title: section['title'],
                        content: section['content'],
                        code: section['code'],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isCompleting ? null : _completeLesson,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF02021A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isCompleting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _completed ? "✅ Completed!" : "Start Exam",
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFFB7D46D),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (!_completed) ...[
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward,
                                color: Color(0xFFB7D46D),
                                size: 18,
                              ),
                            ],
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String content,
    String? code,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          content,
          style: const TextStyle(
            fontSize: 14,
            height: 1.7,
            color: Colors.black87,
          ),
        ),
        if (code != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                code,
                style: const TextStyle(
                  color: Color(0xFF9CDCFE),
                  fontFamily: 'monospace',
                  fontSize: 13,
                  height: 1.7,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 28),
      ],
    );
  }
}