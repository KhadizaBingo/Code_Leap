import 'package:flutter/material.dart';
import 'package:code_leap/screens/auth_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final AuthService _authService = AuthService();

  List<dynamic> _questions = [];
  Map<String, dynamic>? _progress;
  bool _isLoading = true;
  bool _isSubmitting = false;

  int _currentIndex = 0;
  String? _selectedAnswer;
  String? _correctAnswer;
  bool _answered = false;
  int _score = 0;
  bool _quizFinished = false;
  int _xpEarned = 0;
  Map<String, String> _answers = {};
  List<int> _questionIds = [];
  Map<String, dynamic>? _finalProgress;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    setState(() => _isLoading = true);
    try {
      final data = await _authService.getQuickQuiz();
      if (data != null && mounted) {
        setState(() {
          _questions = data['questions'] ?? [];
          _progress = data['progress'];
          _questionIds = _questions.map<int>((q) => q['id'] as int).toList();
          _isLoading = false;
        });
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      print('❌ Error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitQuiz() async {
    setState(() => _isSubmitting = true);
    try {
      final result = await _authService.submitQuickQuiz(_answers, _questionIds);
      if (result != null && mounted) {
        setState(() {
          _score = result['correct'] ?? 0;
          _xpEarned = result['xp_earned'] ?? 0;
          _finalProgress = result['progress'];
          _quizFinished = true;
          _isSubmitting = false;
        });
      }
    } catch (e) {
      print('❌ Submit error: $e');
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
      if (answer == correct) _score++;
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
              ? _buildNoQuestions()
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
    final seen = _progress?['seen'] ?? 0;
    final total = _progress?['total'] ?? 59;
    final percent = _progress?['percent'] ?? 0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              // Back button
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Title
              const Text(
                "⚡ Quick Quiz",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              // Overall progress badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "$seen/$total done",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ✅ Overall progress bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Overall Progress",
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  Text(
                    "$percent%",
                    style: const TextStyle(
                      color: Color(0xFFB7D46D),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percent / 100,
                  backgroundColor: Colors.white24,
                  color: const Color(0xFFB7D46D),
                  minHeight: 6,
                ),
              ),
            ],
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
    final lang = question['language']?.toString().toUpperCase() ?? 'GENERAL';

    return Column(
      children: [
        _buildTopBar(),

        Expanded(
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
                  // Question counter + language tag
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB7D46D).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          lang,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2B2200),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Question progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: current / total,
                      backgroundColor: Colors.grey.shade200,
                      color: const Color(0xFFB7D46D),
                      minHeight: 4,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Score
                  Text(
                    "Score: $_score / $total",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),

                  const SizedBox(height: 20),

                  // Question text
                  Text(
                    question['question'] ?? '',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Options
                  _buildOption('a', question['option_a'] ?? ''),
                  _buildOption('b', question['option_b'] ?? ''),
                  _buildOption('c', question['option_c'] ?? ''),
                  _buildOption('d', question['option_d'] ?? ''),

                  // Feedback
                  if (_answered) _buildFeedback(question),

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
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _currentIndex < _questions.length - 1
                                  ? "Next Question →"
                                  : "Finish Quiz",
                              style: const TextStyle(
                                fontSize: 16,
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

        const SizedBox(height: 16),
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

    if (_answered) {
      if (isCorrect) {
        borderColor = Colors.green;
        bgColor = Colors.green.withOpacity(0.08);
        trailingIcon = const Icon(
          Icons.check_circle_outline,
          color: Colors.green,
          size: 22,
        );
      } else if (isWrong) {
        borderColor = Colors.red;
        bgColor = Colors.red.withOpacity(0.08);
        trailingIcon = const Icon(
          Icons.cancel_outlined,
          color: Colors.red,
          size: 22,
        );
      }
    } else if (isSelected) {
      borderColor = const Color(0xFFB7D46D);
      bgColor = const Color(0xFFB7D46D).withOpacity(0.1);
    }

    return GestureDetector(
      onTap: () => _selectAnswer(key),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isCorrect
                    ? Colors.green
                    : isWrong
                    ? Colors.red
                    : isSelected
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
                    color: (isCorrect || isWrong || isSelected)
                        ? Colors.white
                        : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
            if (trailingIcon != null) trailingIcon,
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // FEEDBACK BOX
  // ─────────────────────────────────────────
  Widget _buildFeedback(dynamic question) {
    final isCorrect = _selectedAnswer == _correctAnswer;
    final explanation =
        question['explanation'] ??
        (isCorrect
            ? "Correct! Well done."
            : "The correct answer is highlighted above.");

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
                    color: isCorrect ? Colors.green : Colors.orange,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  explanation,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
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

    final seenNow = _finalProgress?['seen'] ?? 0;
    final totalQ = _finalProgress?['total'] ?? 59;
    final overallPercent = _finalProgress?['percent'] ?? 0;
    final totalAnswered = _finalProgress?['total_answered'] ?? 0;
    final totalCorrect = _finalProgress?['total_correct'] ?? 0;
    final accuracy = totalAnswered > 0
        ? (totalCorrect / totalAnswered * 100).toInt()
        : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 10),

          // Result card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  passed ? "🎉" : "😅",
                  style: const TextStyle(fontSize: 56),
                ),
                const SizedBox(height: 12),
                Text(
                  passed ? "Great Job!" : "Keep Practicing!",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "$_score / $total correct  •  $percent%",
                  style: const TextStyle(fontSize: 15, color: Colors.grey),
                ),

                const SizedBox(height: 20),

                // Score circle
                Container(
                  width: 100,
                  height: 100,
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
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: passed ? Colors.green : Colors.orange,
                      ),
                    ),
                  ),
                ),

                if (_xpEarned > 0) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB7D46D).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          "+$_xpEarned XP earned!",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ✅ Overall progress card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "📊 Your Quiz Progress",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),

                const SizedBox(height: 16),

                // Progress bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "$seenNow / $totalQ questions seen",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "$overallPercent%",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB7D46D),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: overallPercent / 100,
                    backgroundColor: Colors.grey.shade200,
                    color: const Color(0xFFB7D46D),
                    minHeight: 10,
                  ),
                ),

                const SizedBox(height: 16),

                // Stats row
                Row(
                  children: [
                    _buildStatBox(
                      "Total Answered",
                      "$totalAnswered",
                      Icons.quiz,
                      Colors.blue,
                    ),
                    const SizedBox(width: 10),
                    _buildStatBox(
                      "Accuracy",
                      "$accuracy%",
                      Icons.track_changes,
                      Colors.green,
                    ),
                    const SizedBox(width: 10),
                    _buildStatBox(
                      "Correct",
                      "$totalCorrect",
                      Icons.check_circle_outline,
                      Colors.orange,
                    ),
                  ],
                ),

                if (overallPercent == 100) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.withOpacity(0.4)),
                    ),
                    child: const Row(
                      children: [
                        Text("🏆", style: TextStyle(fontSize: 24)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Amazing! You've seen all questions!\nStarting over with new attempts.",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Buttons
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
                "Back to Home",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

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
                  _questionIds = [];
                  _quizFinished = false;
                  _xpEarned = 0;
                  _finalProgress = null;
                });
                _loadQuiz();
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Next 5 Questions →",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: color,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoQuestions() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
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
              "No Questions Available",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Add questions in Django admin\nunder General Quiz",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF02021A),
              ),
              child: const Text(
                "Back to Home",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
