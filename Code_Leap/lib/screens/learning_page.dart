import 'package:flutter/material.dart';
import 'package:code_leap/screens/course_page.dart';
import 'package:code_leap/screens/auth_service.dart';

class LearningPage extends StatefulWidget {
  final String? recommendedLanguage;

  const LearningPage({super.key, this.recommendedLanguage});

  @override
  State<LearningPage> createState() => _LearningPageState();
}

class _LearningPageState extends State<LearningPage> {
  final AuthService _authService = AuthService();
  List<dynamic> _courses = [];
  bool _isLoading = true;

  // Fallback course IDs — update to match your Django IDs
  final Map<String, int> _courseIds = {
    'Python': 1,
    'Java': 2,
    'C': 3,
    'C++': 4,
  };

  // Language display data
  final Map<String, Map<String, dynamic>> _languageData = {
    "Python": {
      "desc":
          "Python is like talking to your computer in simple English. "
          "You give instructions, and it follows like a loyal assistant "
          "But make one mistake, and it's like: I have no idea what you mean  "
          "It's used for apps, games, and AI  "
          "Learning Python = confusion + frustration + OMG I DID IT ",
      "img": "assets/python.png",
    },
    "C": {
      "desc":
          "C is that strict teacher who doesn't care about your feelings. "
          "You forgot a semicolon? Boom  error. "
          "You want memory? Manage it yourself. "
          "But once you master C… you unlock programming boss level.",
      "img": "assets/c.png",
    },
    "C++": {
      "desc":
          "C++ is C… but went to the gym and learned extra skills. "
          "Why be simple when you can be powerful AND confusing? "
          "Classes, objects, pointers — everything in one place. "
          "Hard mode programming with premium weapons.",
      "img": "assets/cpp.png",
    },
    "Java": {
      "desc":
          "Java is that overprotective parent. "
          "Don't worry, I'll handle memory for you. "
          "Be structured and proper. Write once, run anywhere  "
          "Clean and professional programming language.",
      "img": "assets/java.png",
    },
  };

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() => _isLoading = true);
    try {
      final courses = await _authService.getCourses();
      if (mounted) {
        setState(() {
          _courses = courses;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error loading courses: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Get course ID from Django courses or fallback map
  int _getCourseId(String languageName) {
    for (var course in _courses) {
      final lang = course['language']?.toString().toLowerCase();
      final name = languageName.toLowerCase();
      if (lang == name ||
          (name == 'c++' && lang == 'cpp') ||
          (name == 'c' && lang == 'c')) {
        return course['id'];
      }
    }
    return _courseIds[languageName] ?? 1;
  }

  // Get progress for a language from Django
  double _getProgress(String languageName) {
    for (var course in _courses) {
      final lang = course['language']?.toString().toLowerCase();
      final name = languageName.toLowerCase();
      if (lang == name ||
          (name == 'c++' && lang == 'cpp') ||
          (name == 'c' && lang == 'c')) {
        final total = course['total_lessons'] ?? 0;
        final completed = course['completed_lessons'] ?? 0;
        return total > 0 ? completed / total : 0.0;
      }
    }
    return 0.0;
  }

  Widget _buildTile(String name) {
    // ✅ FIX: Case-insensitive comparison so "python", "PYTHON", "Python" all match
    final bool isRecommended =
        widget.recommendedLanguage?.toLowerCase().trim() ==
        name.toLowerCase().trim();

    final data =
        _languageData[name] ??
        {"desc": "Learn $name programming.", "img": "assets/python.png"};
    final double progress = _getProgress(name);
    final int courseId = _getCourseId(name);

    return LanguageTile(
      name: name,
      description: data["desc"],
      image: data["img"],
      isRecommended: isRecommended,
      progress: progress,
      courseId: courseId,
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
          child: Stack(
            children: [
              // 🔙 BACK BUTTON
              Positioned(
                top: 10,
                left: 10,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),

              // MAIN CARD
              Center(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Start Learning",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "Choose a language to begin your journey",
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 15),

                        // Loading indicator
                        if (_isLoading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else ...[
                          _buildTile("Python"),
                          _buildTile("C"),
                          _buildTile("C++"),
                          _buildTile("Java"),
                        ],
                      ],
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

class LanguageTile extends StatelessWidget {
  final String name;
  final String description;
  final String image;
  final bool isRecommended;
  final double progress;
  final int courseId;

  const LanguageTile({
    super.key,
    required this.name,
    required this.description,
    required this.image,
    required this.courseId,
    this.isRecommended = false,
    this.progress = 0.0,
  });

  // Only first sentence preview
  String getPreview(String text) {
    int index = text.indexOf('.');
    return index != -1 ? text.substring(0, index + 1) : text;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // ✅ Goes to CoursePage next
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CoursePage(
              language: name,
              description: description,
              imagePath: image,
              courseId: courseId,
              progress: progress,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRecommended
                ? const Color(0xFFB7D46D)
                : Colors.grey.shade300,
            width: isRecommended ? 2 : 1,
          ),
          boxShadow: isRecommended
              ? [
                  BoxShadow(
                    color: const Color(0xFFB7D46D).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.code),
                const SizedBox(width: 10),
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(width: 8),
                // ⭐ Recommended badge
                if (isRecommended)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB7D46D),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      "⭐ Recommended",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            // First sentence only preview
            Text(
              getPreview(description),
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),

            // Progress bar from Django (only shown if progress > 0)
            if (progress > 0) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Progress",
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                  Text(
                    "${(progress * 100).toInt()}%",
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB7D46D),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey.shade200,
                  color: const Color(0xFFB7D46D),
                  minHeight: 5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
