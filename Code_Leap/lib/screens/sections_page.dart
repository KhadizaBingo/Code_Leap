import 'package:flutter/material.dart';
import 'package:code_leap/screens/auth_service.dart';
import 'package:code_leap/screens/lesson_page.dart';

class SectionsPage extends StatefulWidget {
  final String level;
  final int courseId;
  final List<String>? sections;

  const SectionsPage({
    super.key,
    required this.level,
    required this.courseId,
    this.sections,
  });

  @override
  State<SectionsPage> createState() => _SectionsPageState();
}

class _SectionsPageState extends State<SectionsPage> {
  final AuthService _authService = AuthService();
  List<dynamic> _lessons = [];
  bool _isLoading = true;

  List<String> get defaultSections => [
    "Introduction",
    "Basics",
    "Input & Output",
    "Variables",
    "Operators",
  ];

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  Future<void> _loadLessons() async {
    setState(() => _isLoading = true);
    try {
      final course = await _authService.getCourseDetail(widget.courseId);
      if (course != null && mounted) {
        setState(() {
          _lessons = course['lessons'] ?? [];
          _isLoading = false;
        });
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      print('❌ Error loading lessons: $e');
      if (mounted) setState(() => _isLoading = false);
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
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TOP BAR
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    Text(
                      widget.level,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  "Sections inside this level",
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 10),

                // Progress summary
                if (!_isLoading && _lessons.isNotEmpty) _buildProgressSummary(),

                const SizedBox(height: 20),

                // LESSONS LIST
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : _lessons.isEmpty
                      ? _buildFallbackList()
                      : RefreshIndicator(
                          onRefresh: _loadLessons,
                          child: ListView.builder(
                            itemCount: _lessons.length,
                            itemBuilder: (context, index) {
                              final lesson = _lessons[index];
                              final isCompleted = lesson['completed'] == true;
                              return _buildLessonTile(
                                index: index,
                                lesson: lesson,
                                isCompleted: isCompleted,
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSummary() {
    final completed = _lessons.where((l) => l['completed'] == true).length;
    final total = _lessons.length;
    final progress = total > 0 ? completed / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "$completed / $total sections completed",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "${(progress * 100).toInt()}%",
                style: const TextStyle(
                  color: Color(0xFFB7D46D),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white24,
              color: const Color(0xFFB7D46D),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonTile({
    required int index,
    required dynamic lesson,
    required bool isCompleted,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LessonPage(
              lessonId: lesson['id'],
              lessonTitle: lesson['title'],
            ),
          ),
        ).then((_) => _loadLessons());
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isCompleted
              ? Colors.green.withOpacity(0.15)
              : Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isCompleted
                ? Colors.green.withOpacity(0.4)
                : Colors.white.withOpacity(0.25),
          ),
        ),
        child: Row(
          children: [
            // Icon — book or check
            Icon(
              isCompleted ? Icons.check_circle : Icons.book,
              color: isCompleted ? Colors.greenAccent : Colors.white,
            ),

            const SizedBox(width: 12),

            // Title and XP
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Section ${index + 1}: ${lesson['title'] ?? 'Lesson ${index + 1}'}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        "+${lesson['xp_reward'] ?? 10} XP",
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 11,
                        ),
                      ),
                      if (isCompleted) ...[
                        const SizedBox(width: 8),
                        const Text(
                          "✅ Done",
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Arrow
            const Icon(Icons.arrow_forward, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  // Fallback when API returns empty
  Widget _buildFallbackList() {
    return ListView.builder(
      itemCount: defaultSections.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.25)),
          ),
          child: Row(
            children: [
              const Icon(Icons.book, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Section ${index + 1}: ${defaultSections[index]}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward, color: Colors.white70),
            ],
          ),
        );
      },
    );
  }
}
