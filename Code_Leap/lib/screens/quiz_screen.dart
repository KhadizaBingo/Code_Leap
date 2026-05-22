import 'package:flutter/material.dart';
import 'package:code_leap/screens/auth_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final AuthService _authService = AuthService();

  // Hardcoded general questions across all languages
  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'What is the correct syntax to print "Hello" in Python?',
      'option_a': 'echo("Hello")',
      'option_b': 'print("Hello")',
      'option_c': 'console.log("Hello")',
      'option_d': 'println("Hello")',
      'correct': 'b',
      'language': 'Python',
    },
    {
      'question': 'Which symbol is used for single-line comments in Java?',
      'option_a': '#',
      'option_b': '/*',
      'option_c': '//',
      'option_d': '--',
      'correct': 'c',
      'language': 'Java',
    },
    {
      'question': 'What does CPU stand for?',
      'option_a': 'Central Process Unit',
      'option_b': 'Computer Personal Unit',
      'option_c': 'Central Processing Unit',
      'option_d': 'Core Processing Unit',
      'correct': 'c',
      'language': 'General',
    },
    {
      'question': 'Which of these is a valid variable name in C?',
      'option_a': '2variable',
      'option_b': 'my-var',
      'option_c': 'my_var',
      'option_d': 'my var',
      'correct': 'c',
      'language': 'C',
    },
    {
      'question': 'In Python, which keyword is used to define a function?',
      'option_a': 'function',
      'option_b': 'def',
      'option_c': 'fun',
      'option_d': 'define',
      'correct': 'b',
      'language': 'Python',
    },
    {
      'question': 'What is the output of: print(2 ** 3) in Python?',
      'option_a': '6',
      'option_b': '5',
      'option_c': '9',
      'option_d': '8',
      'correct': 'd',
      'language': 'Python',
    },
    {
      'question': 'Which data type stores True or False in programming?',
      'option_a': 'String',
      'option_b': 'Integer',
      'option_c': 'Boolean',
      'option_d': 'Float',
      'correct': 'c',
      'language': 'General',
    },
    {
      'question': 'In Java, which method is the entry point of a program?',
      'option_a': 'start()',
      'option_b': 'main()',
      'option_c': 'run()',
      'option_d': 'init()',
      'correct': 'b',
      'language': 'Java',
    },
    {
      'question': 'What does HTML stand for?',
      'option_a': 'Hyper Text Markup Language',
      'option_b': 'High Tech Modern Language',
      'option_c': 'Hyper Transfer Markup Language',
      'option_d': 'Home Tool Markup Language',
      'correct': 'a',
      'language': 'General',
    },
    {
      'question': 'In C++, which operator is used to access class members?',
      'option_a': '->',
      'option_b': '::',
      'option_c': '.',
      'option_d': 'Both A and C',
      'correct': 'd',
      'language': 'C++',
    },
  ];

  int _currentIndex = 0;
  String? _selectedAnswer;
  int _score = 0;
  bool _quizFinished = false;
  int _xpEarned = 0;
  List<Map<String, dynamic>> _shuffledQuestions = [];

  @override
  void initState() {
    super.initState();
    // Shuffle questions for variety
    _shuffledQuestions = List.from(_questions)..shuffle();
    // Take only 5 questions per session
    _shuffledQuestions = _shuffledQuestions.take(5).toList();
  }

  void _selectAnswer(String answer) {
    setState(() => _selectedAnswer = answer);
  }

  Future<void> _nextQuestion() async {
    if (_selectedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select an answer first!"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final question = _shuffledQuestions[_currentIndex];
    if (_selectedAnswer == question['correct']) {
      _score++;
    }

    if (_currentIndex < _shuffledQuestions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
      });
    } else {
      // Calculate XP
      final percent = (_score / _shuffledQuestions.length * 100).toInt();
      int xp = 0;
      if (percent == 100)
        xp = 30;
      else if (percent >= 80)
        xp = 20;
      else if (percent >= 60)
        xp = 10;
      else if (percent >= 40)
        xp = 5;

      // Award XP via API if earned
      if (xp > 0) {
        // Use a general submit or just show locally
        // since this is not tied to a specific lesson
      }

      setState(() {
        _xpEarned = xp;
        _quizFinished = true;
      });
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
          child: _quizFinished ? _buildResult() : _buildQuizContent(),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, size: 16, color: Colors.white70),
            label: const Text(
              "Exit Quiz",
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              "⚡ Quick Quiz",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizContent() {
    final question = _shuffledQuestions[_currentIndex];
    final total = _shuffledQuestions.length;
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
                    // Language tag + counter
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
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
                            question['language'],
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2B2200),
                            ),
                          ),
                        ),
                        Text(
                          "Question $current of $total",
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

                    // Score
                    Text(
                      "Score: $_score / $total",
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),

                    const SizedBox(height: 12),

                    // Question
                    Text(
                      question['question'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Options
                    _buildOption('a', question['option_a']),
                    _buildOption('b', question['option_b']),
                    _buildOption('c', question['option_c']),
                    _buildOption('d', question['option_d']),

                    const SizedBox(height: 20),

                    // Next button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _nextQuestion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedAnswer != null
                              ? const Color(0xFF02021A)
                              : Colors.grey.shade400,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _currentIndex < _shuffledQuestions.length - 1
                              ? "Next Question →"
                              : "Finish Quiz",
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
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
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

  Widget _buildResult() {
    final total = _shuffledQuestions.length;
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

              if (_xpEarned > 0)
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

              const SizedBox(height: 28),

              // Back button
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

              const SizedBox(height: 12),

              // Play again
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _shuffledQuestions = List.from(_questions)..shuffle();
                      _shuffledQuestions = _shuffledQuestions.take(5).toList();
                      _currentIndex = 0;
                      _selectedAnswer = null;
                      _score = 0;
                      _quizFinished = false;
                      _xpEarned = 0;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF02021A), width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Play Again",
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
}
