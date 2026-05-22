import 'package:flutter/material.dart';
import 'package:code_leap/screens/auth_service.dart';

class LessonQuizPage extends StatefulWidget {
  final int lessonId;
  final String lessonTitle;

  const LessonQuizPage({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  @override
  State<LessonQuizPage> createState() => _LessonQuizPageState();
}

class _LessonQuizPageState extends State<LessonQuizPage> {
  final AuthService _authService = AuthService();

  List<dynamic> _questions = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  int _currentIndex = 0;
  String? _selectedAnswer;
  int _score = 0;
  bool _quizFinished = false;
  int _xpEarned = 0;

  Map<String, String> _answers = {};

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    setState(() => _isLoading = true);
    try {
      final data = await _authService.getLessonQuiz(widget.lessonId);
      if (data != null && mounted) {
        setState(() {
          _questions = data['questions'] ?? [];
          _isLoading = false;
        });
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      print('❌ Error loading quiz: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitQuiz() async {
    setState(() => _isSubmitting = true);
    try {
      final result = await _authService.submitQuiz(widget.lessonId, _answers);
      if (result != null && mounted) {
        setState(() {
          _score = result['correct'] ?? 0;
          _xpEarned = result['xp_earned'] ?? 0;
          _quizFinished = true;
          _isSubmitting = false;
        });
      }
    } catch (e) {
      print('❌ Error submitting: $e');
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _selectAnswer(String answer) {
    setState(() => _selectedAnswer = answer);
  }

  void _nextQuestion() {
    if (_selectedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select an answer first!"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final question = _questions[_currentIndex];
    _answers[question['id'].toString()] = _selectedAnswer!;

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
      });
    } else {
      _submitQuiz();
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
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : _questions.isEmpty
              ? _buildNoQuiz()
              : _quizFinished
              ? _buildResult()
              : _buildQuizContent(),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // TOP BAR
  // ─────────────────────────────────────────
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, size: 16, color: Colors.black54),
            label: const Text(
              "Back to Levels",
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // QUIZ CONTENT
  // ─────────────────────────────────────────
  Widget _buildQuizContent() {
    final question = _questions[_currentIndex];
    final total = _questions.length;
    final current = _currentIndex + 1;

    return Column(
      children: [
        _buildTopBar(),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question counter + score
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Question $current of $total",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          "Score: $_score / $total",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: current / total,
                        backgroundColor: Colors.grey.shade200,
                        color: const Color(0xFFB7D46D),
                        minHeight: 5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Question text
                    Text(
                      question['question'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Options
                    _buildOption('a', question['option_a'] ?? ''),
                    _buildOption('b', question['option_b'] ?? ''),
                    _buildOption('c', question['option_c'] ?? ''),
                    _buildOption('d', question['option_d'] ?? ''),

                    const SizedBox(height: 24),

                    // Next / Submit button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _nextQuestion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedAnswer != null
                              ? const Color(0xFF02021A)
                              : Colors.grey.shade400,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSubmitting
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                _currentIndex < _questions.length - 1
                                    ? "Next Question →"
                                    : "Submit Answer",
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────
  // OPTION TILE
  // ─────────────────────────────────────────
  Widget _buildOption(String key, String text) {
    final isSelected = _selectedAnswer == key;

    return GestureDetector(
      onTap: () => _selectAnswer(key),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFB7D46D).withOpacity(0.15)
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? const Color(0xFFB7D46D) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Option letter circle
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFB7D46D)
                    : Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  key.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isSelected ? Colors.white : Colors.grey,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Option text
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),

            // Check icon when selected
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFFB7D46D),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // RESULT SCREEN
  // ─────────────────────────────────────────
  Widget _buildResult() {
    final total = _questions.length;
    final percent = total > 0 ? (_score / total * 100).toInt() : 0;
    final passed = percent >= 60;

    return Center(
      child: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Result emoji
              Text(passed ? "🎉" : "😅", style: const TextStyle(fontSize: 64)),

              const SizedBox(height: 16),

              Text(
                passed ? "Great Job!" : "Keep Practicing!",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                "$_score / $total correct",
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),

              const SizedBox(height: 20),

              // Score circle
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: passed
                      ? Colors.green.withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                  border: Border.all(
                    color: passed ? Colors.green : Colors.orange,
                    width: 4,
                  ),
                ),
                child: Center(
                  child: Text(
                    "$percent%",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: passed ? Colors.green : Colors.orange,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // XP earned badge
              if (_xpEarned > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB7D46D).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFB7D46D).withOpacity(0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        "+$_xpEarned XP earned!",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 28),

              // Back to Lessons button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF02021A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Back to Lessons",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Try Again button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _currentIndex = 0;
                      _selectedAnswer = null;
                      _score = 0;
                      _answers = {};
                      _quizFinished = false;
                      _xpEarned = 0;
                    });
                    _loadQuiz();
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF02021A), width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Try Again",
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF02021A),
                      fontWeight: FontWeight.bold,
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

  // ─────────────────────────────────────────
  // NO QUIZ SCREEN
  // ─────────────────────────────────────────
  Widget _buildNoQuiz() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("📭", style: TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            const Text(
              "No Quiz Available",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "This lesson doesn't have a quiz yet.\nCheck back later!",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF02021A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Back to Lesson",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
