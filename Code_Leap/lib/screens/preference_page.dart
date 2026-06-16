import 'package:flutter/material.dart';
import 'package:code_leap/screens/auth_service.dart';
import 'package:code_leap/screens/home_page.dart';

class PreferencePage extends StatefulWidget {
  final String username; // ✅ Added so we can pass it to HomePage

  const PreferencePage({super.key, required this.username});

  @override
  State<PreferencePage> createState() => _PreferencePageState();
}

class _PreferencePageState extends State<PreferencePage> {
  final AuthService _authService = AuthService();
  String? selected;
  String? suggestion;
  bool showRecommendation = false;
  bool _isLoading = false;

  final Map<String, int> _courseIds = {
    'Python': 1,
    'Java': 2,
    'C': 3,
    'C++': 4,
  };

  final Map<String, String> _languageIcons = {
    'Python': '🐍',
    'Java': '☕',
    'C': '⚙️',
    'C++': '🔧',
  };

  final Map<String, String> _languageDesc = {
    'Python': 'Perfect for beginners. Simple syntax, powerful results.',
    'Java': 'Industry standard. Build apps, backends, and more.',
    'C': 'Low-level power. Understand how computers really work.',
    'C++': 'C with superpowers. Fast and object-oriented.',
  };

  String getSuggestion(String answer) {
    switch (answer) {
      case "I'm new":
        return "Python";
      case "Python":
        return "C";
      case "C":
        return "C++";
      case "C++":
        return "Java";
      case "Java":
        return "Python";
      default:
        return "Python";
    }
  }

  int _getCourseId(String language) {
    return _courseIds[language] ?? 1;
  }

  Future<void> _startLearning() async {
    if (suggestion == null) return;

    setState(() => _isLoading = true);

    final courseId = _getCourseId(suggestion!);
    final course = await _authService.getCourseDetail(courseId);

    setState(() => _isLoading = false);

    if (!mounted) return;

    // ✅ Go to HomePage first, which then forwards to LearningPage
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(
          username: widget.username,
          recommendedLanguage: suggestion, // ✅ passed through
        ),
      ),
    );
  }

  Widget option(String text) {
    bool isSelected = selected == text;
    return GestureDetector(
      onTap: () {
        setState(() {
          selected = text;
          showRecommendation = false;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFB7D46D).withOpacity(0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFB7D46D) : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? const Color(0xFFB7D46D) : Colors.grey,
            ),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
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
          child: Stack(
            children: [
              /*

              Positioned(
                top: 10,
                left: 10,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
              */
              Center(
                child: SingleChildScrollView(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Text(
                          "Question 4 of 4",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "Which programming languages are you already familiar with?",
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 20),

                        option("I'm new"),
                        option("Python"),
                        option("C"),
                        option("C++"),
                        option("Java"),

                        const SizedBox(height: 20),

                        if (selected != null && !showRecommendation)
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  suggestion = getSuggestion(selected!);
                                  showRecommendation = true;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFB7D46D),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                "Start Learning",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                        if (showRecommendation) ...[
                          const SizedBox(height: 20),

                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB7D46D).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFB7D46D).withOpacity(0.4),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "We recommend:",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Text(
                                      _languageIcons[suggestion] ?? '📘',
                                      style: const TextStyle(fontSize: 36),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          suggestion ?? '',
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          _languageDesc[suggestion] ??
                                              'Great choice!',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // ✅ Start Learning → HomePage → LearningPage
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _startLearning,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF02021A),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.play_arrow,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          "Start Learning",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Browse All → HomePage with recommendation
                          // SizedBox(
                          //   width: double.infinity,
                          //   height: 44,
                          //   child: OutlinedButton(
                          //     onPressed: () {
                          //       Navigator.push(
                          //         context,
                          //         MaterialPageRoute(
                          //           builder: (context) => HomePage(
                          //             username: widget.username, // ✅
                          //             recommendedLanguage: suggestion, // ✅
                          //           ),
                          //         ),
                          //       );
                          //     },
                          //     style: OutlinedButton.styleFrom(
                          //       side: const BorderSide(
                          //         color: Color(0xFFB7D46D),
                          //         width: 2,
                          //       ),
                          //       shape: RoundedRectangleBorder(
                          //         borderRadius: BorderRadius.circular(12),
                          //       ),
                          //     ),
                          //     child: const Text(
                          //       "Browse All Languages",
                          //       style: TextStyle(
                          //         color: Colors.black87,
                          //         fontWeight: FontWeight.w600,
                          //       ),
                          //     ),
                          //   ),
                          // // ),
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
