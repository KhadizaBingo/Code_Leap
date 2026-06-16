import 'package:flutter/material.dart';
import 'package:code_leap/screens/auth_service.dart';
import 'package:code_leap/screens/lesson_page.dart';
import 'package:code_leap/screens/learning_page.dart';

class ResumePage extends StatefulWidget {
  const ResumePage({super.key});

  @override
  State<ResumePage> createState() => _ResumePageState();
}

class _ResumePageState extends State<ResumePage> {
  final AuthService _authService = AuthService();
  Map? _resumeData;
  bool _isLoading = true;

  final Map<String, String> _langIcons = {
    'python': '🐍',
    'java': '☕',
    'c': '⚙️',
    'cpp': '🔧',
  };

  final Map<String, Color> _langColors = {
    'python': const Color(0xFF3776AB),
    'java': const Color(0xFFE76F00),
    'c': const Color(0xFF5C6BC0),
    'cpp': const Color(0xFF00BCD4),
  };

  @override
  void initState() {
    super.initState();
    _loadAndNavigate();
  }

  Future<void> _loadAndNavigate() async {
    setState(() => _isLoading = true);

    try {
      final data = await _authService.getResumeData();

      if (!mounted) return;

      setState(() {
        _resumeData = data;
        _isLoading = false;
      });

      // ✅ Navigate directly to next lesson if exists
      if (data != null &&
          data['has_progress'] == true &&
          data['next_lesson'] != null) {
        final nextLesson = data['next_lesson'];

        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => LessonPage(
              lessonId: nextLesson['id'] as int,
              lessonTitle: nextLesson['title']?.toString() ?? '',
            ),
          ),
        );
      }
    } catch (e) {
      print('Resume error: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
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
          child: Column(
            children: [
              // TOP BAR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Text(
                      "Resume Learning",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: _isLoading
                    ? _buildLoading()
                    : _resumeData == null ||
                          _resumeData!['has_progress'] == false
                    ? _buildNoProgress()
                    : _resumeData!['next_lesson'] == null
                    ? _buildAllComplete()
                    : _buildLoading(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 20),
          Text(
            "Finding where you left off...",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildAllComplete() {
    final lastCourse = _resumeData?['last_course'] as Map?;
    final lang = lastCourse?['language']?.toString() ?? 'python';
    final icon = _langIcons[lang] ?? '📘';
    final color = _langColors[lang] ?? Colors.green;

    // ✅ Null-safe courses_progress
    final coursesProgress = (_resumeData?['courses_progress'] as List?) ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Complete card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFB7D46D), width: 2),
            ),
            child: Column(
              children: [
                const Text("🏆", style: TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                Text(
                  "${lastCourse?['title'] ?? 'Course'} Complete!",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  "Amazing! You finished all lessons.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(icon, style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lastCourse?['title']?.toString() ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const Text(
                            "All lessons completed ✓",
                            style: TextStyle(color: Colors.green, fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Courses progress
          if (coursesProgress.isNotEmpty) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "All Your Courses",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...coursesProgress
                .map((course) => _buildCourseProgressBar(course))
                .toList(),
            const SizedBox(height: 16),
          ],

          // Start new course
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LearningPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF02021A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                "Start a New Course",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseProgressBar(dynamic course) {
    final lang = course['language']?.toString() ?? 'python';
    final icon = _langIcons[lang] ?? '📘';
    final color = _langColors[lang] ?? Colors.green;
    final percent = (course['percent'] as num?)?.toInt() ?? 0;
    final done = (course['completed_lessons'] as num?)?.toInt() ?? 0;
    final total = (course['total_lessons'] as num?)?.toInt() ?? 0;
    final isComplete = course['is_complete'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  course['title']?.toString() ?? '',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (isComplete)
                const Icon(Icons.check_circle, color: Colors.green, size: 20)
              else
                Text(
                  "$done/$total",
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent / 100,
              backgroundColor: Colors.grey.shade200,
              color: isComplete ? Colors.green : color,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoProgress() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("📚", style: TextStyle(fontSize: 60)),
              const SizedBox(height: 16),
              const Text(
                "No Progress Yet",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Complete at least one lesson\nto use Resume Learning!",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LearningPage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF02021A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Start Learning Now →",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
