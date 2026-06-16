import 'package:flutter/material.dart';
import 'package:code_leap/screens/auth_service.dart';
import 'package:code_leap/screens/code_practice_page.dart';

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
  String? _correctAnswer;
  bool _answered = false;
  int _score = 0;
  bool _quizFinished = false;
  int _xpEarned = 0;
  bool _isRetry = false;

  Map<String, String> _answers = {};

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  // ─────────────────────────────────────────
  // DETECT LANGUAGE FROM LESSON TITLE
  // ─────────────────────────────────────────
  String _detectLanguage() {
    final title = widget.lessonTitle.toLowerCase();

    // C++ — check BEFORE C to avoid false match
    if (title.contains('c++') ||
        title.contains('vector') ||
        title.contains('template') ||
        title.contains('stl') ||
        title.contains('polymorphism') ||
        title.contains('constructor') ||
        title.contains('encapsulation') ||
        title.contains('input output') && !title.contains('c program')) {
      return 'cpp';
    }

    // Java
    if (title.contains('java') ||
        title.contains('syntax') ||
        title.contains('data type') ||
        title.contains('collections') ||
        title.contains('threads') ||
        title.contains('exception handling') ||
        title.contains('file handling')) {
      return 'java';
    }

    // C — check AFTER C++
    if (title.contains('pointer') ||
        title.contains('memory address') ||
        title.contains('pointer arithmetic') ||
        title.contains('arrays & pointers') ||
        title.contains('structure of c') ||
        title.contains('introduction to c') ||
        title.contains('functions in c') ||
        title.contains('function types') ||
        title.contains('if else') ||
        title.contains('switch case') ||
        title.contains('loops') ||
        title.contains('break & continue') ||
        title.contains('scope')) {
      return 'c';
    }

    // Python (default for all other lessons)
    return 'python';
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
          _isRetry = result['is_retry'] ?? false;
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
    if (_answered) return;

    final question = _questions[_currentIndex];
    final correct = question['correct_answer']?.toString().toLowerCase() ?? '';

    setState(() {
      _selectedAnswer = answer;
      _correctAnswer = correct;
      _answered = true;
      _answers[question['id'].toString()] = answer;
    });
  }

  void _nextQuestion() {
    if (!_answered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select an answer first!"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _correctAnswer = null;
        _answered = false;
      });
    } else {
      _submitQuiz();
    }
  }

  void _openCodePractice() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CodePracticePage(
          language: _detectLanguage(),
          lessonTitle: widget.lessonTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
    final lang = _detectLanguage();
    final Map<String, String> icons = {
      'python': '🐍',
      'java': '☕',
      'c': '⚙️',
      'cpp': '🔧',
    };
    final icon = icons[lang] ?? '💻';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Language icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFB7D46D),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 18)),
            ),
          ),

          // Code Practice button
          GestureDetector(
            onTap: _openCodePractice,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.4)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.terminal, size: 15, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    "Code Practice",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Back button
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
            icon: const Icon(Icons.arrow_back, size: 16, color: Colors.white),
            label: const Text(
              "Back",
              style: TextStyle(color: Colors.white, fontSize: 13),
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
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Counter + score
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Question $current of $total",
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          "Score: ${_answers.entries.where((e) {
                            final q = _questions.firstWhere((q) => q['id'].toString() == e.key, orElse: () => {});
                            return q.isNotEmpty && e.value == q['correct_answer']?.toString().toLowerCase();
                          }).length} / $current",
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

                    const SizedBox(height: 20),

                    // Question
                    Text(
                      question['question'] ?? '',
                      style: const TextStyle(
                        fontSize: 20,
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

                    // Feedback box
                    if (_answered) _buildFeedbackBox(question),

                    const SizedBox(height: 16),

                    // Next button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _nextQuestion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _answered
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
                                    : "Submit Quiz",
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFFB7D46D),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Code Practice button — inside card
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: _openCodePractice,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFFB7D46D),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.terminal,
                          color: Color(0xFFB7D46D),
                          size: 18,
                        ),
                        label: const Text(
                          "💻 Practice Code",
                          style: TextStyle(
                            color: Color(0xFFB7D46D),
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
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
    final isCorrect = _answered && _correctAnswer == key;
    final isWrong = _answered && isSelected && !isCorrect;

    Color borderColor = Colors.grey.shade300;
    Color bgColor = Colors.white;
    Widget? trailingIcon;
    Widget? leadingWidget;

    if (_answered) {
      if (isCorrect) {
        borderColor = Colors.green;
        bgColor = Colors.green.withOpacity(0.08);
        trailingIcon = const Icon(
          Icons.check_circle_outline,
          color: Colors.green,
          size: 22,
        );
        leadingWidget = Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
          ),
        );
      } else if (isWrong) {
        borderColor = Colors.red;
        bgColor = Colors.red.withOpacity(0.08);
        trailingIcon = const Icon(
          Icons.cancel_outlined,
          color: Colors.red,
          size: 22,
        );
        leadingWidget = Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
          ),
        );
      }
    } else if (isSelected) {
      borderColor = const Color(0xFFB7D46D);
      bgColor = const Color(0xFFB7D46D).withOpacity(0.1);
      leadingWidget = Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: Color(0xFFB7D46D),
          shape: BoxShape.circle,
        ),
      );
    }

    return GestureDetector(
      onTap: () => _selectAnswer(key),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            SizedBox(width: 12, child: leadingWidget),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                  fontWeight: isSelected || isCorrect
                      ? FontWeight.w500
                      : FontWeight.normal,
                ),
              ),
            ),
            if (trailingIcon != null) trailingIcon,
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // FEEDBACK BOX
  // ─────────────────────────────────────────
  Widget _buildFeedbackBox(dynamic question) {
    final isCorrect = _selectedAnswer == _correctAnswer;
    final explanation =
        question['explanation'] ??
        (isCorrect
            ? "Great job! That's the correct answer."
            : "The correct answer has been highlighted in green above.");

    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCorrect
            ? Colors.green.withOpacity(0.08)
            : Colors.orange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCorrect
              ? Colors.green.withOpacity(0.3)
              : Colors.orange.withOpacity(0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isCorrect ? "✓" : "✗",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isCorrect ? Colors.green : Colors.orange,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCorrect ? "Correct!" : "Incorrect",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isCorrect ? Colors.green : Colors.orange,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  explanation,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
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
              const SizedBox(height: 8),

              // Emoji
              Text(passed ? "🎉" : "😅", style: const TextStyle(fontSize: 52)),

              const SizedBox(height: 12),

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

              // XP earned
              if (_xpEarned > 0 && !_isRetry)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB7D46D).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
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
                        ),
                      ),
                    ],
                  ),
                ),

              // Retry message
              if (_isRetry)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.info_outline, color: Colors.grey, size: 20),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          "No XP — already earned on first attempt",
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 28),

              // ✅ Code Practice button on result screen
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _openCodePractice,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFB7D46D), width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.terminal, color: Color(0xFFB7D46D)),
                  label: const Text(
                    "💻 Practice Code",
                    style: TextStyle(
                      color: Color(0xFFB7D46D),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Back to Lessons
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

              const SizedBox(height: 10),

              // Try Again
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _currentIndex = 0;
                      _selectedAnswer = null;
                      _correctAnswer = null;
                      _answered = false;
                      _score = 0;
                      _answers = {};
                      _quizFinished = false;
                      _xpEarned = 0;
                      _isRetry = false;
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

            // Code Practice even with no quiz
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _openCodePractice,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFB7D46D), width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.terminal, color: Color(0xFFB7D46D)),
                label: const Text(
                  "💻 Practice Code Instead",
                  style: TextStyle(
                    color: Color(0xFFB7D46D),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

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
