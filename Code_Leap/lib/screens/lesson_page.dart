import 'package:flutter/material.dart';
import 'package:code_leap/screens/lesson_quiz_page.dart';

class LessonPage extends StatelessWidget {
  final int lessonId;
  final String lessonTitle;

  const LessonPage({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  List<Map<String, dynamic>> _getContentSections() {
    final title = lessonTitle.toLowerCase();

    if (title.contains('introduction') || title.contains('print')) {
      return [
        {
          'title': 'Introduction',
          'content':
              'The print() function is one of the most basic and important functions in Python. '
              'It allows you to display text and values on the screen.',
          'code': null,
        },
        {
          'title': 'Basic Syntax',
          'content':
              'To print text, simply use the print() function with your message inside quotes.',
          'code': 'print("Hello, World!")\nprint("Welcome to Python!")',
        },
        {
          'title': 'Printing Variables',
          'content':
              'You can also print variables and combine text with variables.',
          'code':
              'name = "Alice"\nprint("Hello, " + name)\nprint(f"Hello, {name}!")',
        },
      ];
    } else if (title.contains('variable') || title.contains('data type')) {
      return [
        {
          'title': 'Introduction',
          'content':
              'Variables are containers for storing data values. In Python, variables are created when you assign a value to them.',
          'code': null,
        },
        {
          'title': 'Creating Variables',
          'content':
              'Python has no command for declaring a variable. A variable is created the moment you first assign a value to it.',
          'code': 'x = 5\ny = "Hello"\nz = 3.14\nprint(x, y, z)',
        },
        {
          'title': 'Data Types',
          'content':
              'Python has several built-in data types. The most common ones are int, float, str, and bool.',
          'code':
              'age = 25           # int\nprice = 9.99       # float\nname = "Alice"     # str\nis_student = True  # bool',
        },
        {
          'title': 'Type Conversion',
          'content': 'You can convert between types using built-in functions.',
          'code':
              'x = str(25)    # "25"\ny = int("10")  # 10\nz = float(5)   # 5.0',
        },
      ];
    } else if (title.contains('loop') || title.contains('condition')) {
      return [
        {
          'title': 'Introduction',
          'content':
              'Loops allow you to execute a block of code multiple times. Conditions allow your program to make decisions.',
          'code': null,
        },
        {
          'title': 'If Statement',
          'content':
              'Use if statements to execute code only when a condition is true.',
          'code':
              'age = 18\nif age >= 18:\n    print("Adult")\nelse:\n    print("Minor")',
        },
        {
          'title': 'For Loop',
          'content':
              'A for loop is used for iterating over a sequence like a list or range.',
          'code': 'for i in range(5):\n    print(i)\n\n# Output: 0 1 2 3 4',
        },
        {
          'title': 'While Loop',
          'content': 'A while loop repeats as long as a condition is true.',
          'code':
              'count = 0\nwhile count < 5:\n    print(count)\n    count += 1',
        },
      ];
    } else {
      return [
        {
          'title': 'Introduction',
          'content':
              'Welcome to $lessonTitle. In this lesson you will learn the fundamentals step by step.',
          'code': null,
        },
        {
          'title': 'Core Concepts',
          'content':
              'This lesson covers the essential concepts you need to understand for $lessonTitle.',
          'code': '# Example code\nprint("Learning $lessonTitle")',
        },
        {
          'title': 'Practice',
          'content':
              'Now try applying what you have learned. Practice makes perfect!',
          'code': '# Try it yourself\n# Write your code here',
        },
      ];
    }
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
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  // Language indicator (green box)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFB7D46D),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Center(
                      child: Text("🖥️", style: TextStyle(fontSize: 16)),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Lesson title
                  Expanded(
                    child: Text(
                      lessonTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Back to Levels button
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 16,
                      color: Colors.black54,
                    ),
                    label: const Text(
                      "Back to Levels",
                      style: TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // SCROLLABLE CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle
                    const Text(
                      "Learn the fundamentals step by step",
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),

                    const SizedBox(height: 24),

                    // Content sections
                    ...sections.map((section) {
                      return _buildSection(
                        title: section['title'],
                        content: section['content'],
                        code: section['code'],
                      );
                    }),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),

            // BOTTOM BUTTON — navigates to LessonQuizPage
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
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LessonQuizPage(
                          lessonId: lessonId,
                          lessonTitle: lessonTitle,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF02021A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Start",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, color: Colors.white, size: 18),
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
        // Section title
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),

        const SizedBox(height: 10),

        // Section content
        Text(
          content,
          style: const TextStyle(
            fontSize: 14,
            height: 1.7,
            color: Colors.black87,
          ),
        ),

        // Code block
        if (code != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(10),
            ),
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
        ],

        const SizedBox(height: 28),
      ],
    );
  }
}
