import 'package:flutter/material.dart';
import 'package:code_leap/screens/auth_service.dart';
import 'package:code_leap/screens/lesson_page.dart';
import 'package:code_leap/screens/home_page.dart';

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

  String username = "";

  @override
  void initState() {
    super.initState();
    _loadLessons();

    AuthService().getUsername().then((value) {
      if (mounted) {
        setState(() {
          username = value ?? "";
        });
      }
    });
  }

  Future<void> _loadLessons() async {
    setState(() => _isLoading = true);
    try {
      final course = await _authService.getCourseDetail(widget.courseId);
      if (course != null && mounted) {
        final allLessons = course['lessons'] as List? ?? [];
        final levelSections = widget.sections ?? [];

        List<dynamic> filtered = [];

        if (levelSections.isNotEmpty) {
          filtered = allLessons.where((lesson) {
            return levelSections.any(
              (section) =>
                  lesson['title'].toString().toLowerCase().trim() ==
                  section.toString().toLowerCase().trim(),
            );
          }).toList();
        } else {
          filtered = allLessons;
        }

        setState(() {
          _lessons = filtered;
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
                // ✅ TOP BAR (FIXED - ORIGINAL STYLE)
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),

                    // TITLE (KEEP ORIGINAL STYLE - LEFT SIDE)
                    Text(
                      widget.level,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const Spacer(),

                    // HOME BUTTON (TOP RIGHT)
                    IconButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                HomePage(username: username),
                          ),
                          (route) => false,
                        );
                      },
                      icon: const Icon(Icons.home, color: Colors.white),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                const Text(
                  "Sections inside this level",
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 10),

                if (!_isLoading && _lessons.isNotEmpty)
                  _buildProgressSummary(),

                const SizedBox(height: 16),

                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : _lessons.isEmpty
                          ? _buildEmptyState()
                          : RefreshIndicator(
                              onRefresh: _loadLessons,
                              child: ListView.builder(
                                itemCount: _lessons.length,
                                itemBuilder: (context, index) {
                                  final lesson = _lessons[index];
                                  final isCompleted =
                                      lesson['completed'] == true;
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
    final completed =
        _lessons.where((l) => l['completed'] == true).length;
    final total = _lessons.length;
    final progress = total > 0 ? completed / total : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCompleted
                ? Colors.green.withOpacity(0.4)
                : Colors.white.withOpacity(0.25),
          ),
        ),
        child: Row(
          children: [
            Icon(
              isCompleted ? Icons.check_circle : Icons.book,
              color: isCompleted ? Colors.greenAccent : Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Section ${index + 1}: ${lesson['title']}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star,
                          color: Colors.amber, size: 12),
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
                          "✓ Done",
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
            const Icon(Icons.arrow_forward, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("📭", style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          const Text(
            "No lessons found for this level",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            "Make sure lesson titles in Django\nmatch the sections in CourseData",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}