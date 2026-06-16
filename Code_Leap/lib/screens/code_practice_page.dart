import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CodePracticePage extends StatefulWidget {
  final String language;
  final String lessonTitle;

  const CodePracticePage({
    super.key,
    required this.language,
    required this.lessonTitle,
  });

  @override
  State<CodePracticePage> createState() => _CodePracticePageState();
}

class _CodePracticePageState extends State<CodePracticePage> {
  final TextEditingController _codeController = TextEditingController();
  final ScrollController _outputScrollController = ScrollController();

  String _output = '';
  bool _isRunning = false;
  String _selectedLanguage = '';

  // Judge0 language IDs
  final Map<String, int> _languageIds = {
    'python': 71, // Python 3
    'java': 62, // Java
    'c': 50, // C (GCC)
    'cpp': 54, // C++ (GCC)
  };

  // Starter code per language
  final Map<String, String> _starterCode = {
    'python': '''# Python Playground 🐍
# Write your code here and press Run!

print("Hello, World!")

# Try it yourself:
name = "CodeLeap"
print(f"Welcome to {name}!")

# Numbers
x = 10
y = 3
print(f"{x} + {y} = {x + y}")
print(f"{x} * {y} = {x * y}")
''',
    'java': '''// Java Playground ☕
// Write your code here and press Run!

public class Main {
    public static void main(String[] args) {
        System.out.println("Hello, World!");
        
        // Try it yourself:
        String name = "CodeLeap";
        System.out.println("Welcome to " + name + "!");
        
        // Numbers
        int x = 10;
        int y = 3;
        System.out.println(x + " + " + y + " = " + (x + y));
        System.out.println(x + " * " + y + " = " + (x * y));
    }
}
''',
    'c': '''// C Playground ⚙️
// Write your code here and press Run!

#include <stdio.h>

int main() {
    printf("Hello, World!\\n");
    
    // Try it yourself:
    char name[] = "CodeLeap";
    printf("Welcome to %s!\\n", name);
    
    // Numbers
    int x = 10;
    int y = 3;
    printf("%d + %d = %d\\n", x, y, x + y);
    printf("%d * %d = %d\\n", x, y, x * y);
    
    return 0;
}
''',
    'cpp': '''// C++ Playground 🔧
// Write your code here and press Run!

#include <iostream>
using namespace std;

int main() {
    cout << "Hello, World!" << endl;
    
    // Try it yourself:
    string name = "CodeLeap";
    cout << "Welcome to " << name << "!" << endl;
    
    // Numbers
    int x = 10;
    int y = 3;
    cout << x << " + " << y << " = " << (x + y) << endl;
    cout << x << " * " << y << " = " << (x * y) << endl;
    
    return 0;
}
''',
  };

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
    _selectedLanguage = widget.language.toLowerCase();
    _codeController.text =
        _starterCode[_selectedLanguage] ?? '// Write your code here';
  }

  @override
  void dispose() {
    _codeController.dispose();
    _outputScrollController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────
  // RUN CODE via Judge0 API
  // ─────────────────────────────────────────
  Future<void> _runCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      setState(() => _output = '❌ No code to run!');
      return;
    }

    setState(() {
      _isRunning = true;
      _output = '⏳ Running your code...';
    });

    try {
      final languageId = _languageIds[_selectedLanguage] ?? 71;

      // Submit code to Judge0
      final submitRes = await http.post(
        Uri.parse(
          'https://judge0-ce.p.rapidapi.com/submissions?base64_encoded=false&wait=true',
        ),
        headers: {
          'Content-Type': 'application/json',
          'X-RapidAPI-Key':
              'cd9decaf9bmsh46acdd336b49350p1b38abjsn50fab084c19f', // 👈 get free key from rapidapi.com
          'X-RapidAPI-Host': 'judge0-ce.p.rapidapi.com',
        },
        body: jsonEncode({
          'language_id': languageId,
          'source_code': code,
          'stdin': '',
        }),
      );

      if (submitRes.statusCode == 200 || submitRes.statusCode == 201) {
        final result = jsonDecode(submitRes.body);

        String output = '';

        if (result['stdout'] != null && result['stdout'].isNotEmpty) {
          output = result['stdout'];
        }

        if (result['stderr'] != null && result['stderr'].isNotEmpty) {
          output += '\n❌ Error:\n${result['stderr']}';
        }

        if (result['compile_output'] != null &&
            result['compile_output'].isNotEmpty) {
          output += '\n⚠️ Compile:\n${result['compile_output']}';
        }

        if (output.isEmpty) {
          output = '✅ Code ran successfully (no output)';
        }

        setState(() {
          _output = output;
          _isRunning = false;
        });
      } else {
        setState(() {
          _output = '❌ API Error: ${submitRes.statusCode}\n${submitRes.body}';
          _isRunning = false;
        });
      }
    } catch (e) {
      setState(() {
        _output =
            '❌ Network error: $e\n\nMake sure you have internet connection.';
        _isRunning = false;
      });
    }

    // Scroll output to top
    if (_outputScrollController.hasClients) {
      _outputScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _clearCode() {
    setState(() {
      _codeController.text =
          _starterCode[_selectedLanguage] ?? '// Write your code here';
      _output = '';
    });
  }

  void _clearOutput() {
    setState(() => _output = '');
  }

  @override
  Widget build(BuildContext context) {
    final color = _langColors[_selectedLanguage] ?? Colors.green;
    final icon = _langIcons[_selectedLanguage] ?? '💻';

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: SafeArea(
        child: Column(
          children: [
            // ─────────────────────────────────────────
            // TOP BAR
            // ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF2D2D2D),
                border: Border(
                  bottom: BorderSide(color: color.withOpacity(0.5), width: 2),
                ),
              ),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Language icon + name
                  Text(icon, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.lessonTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${_selectedLanguage.toUpperCase()} Playground',
                          style: TextStyle(color: color, fontSize: 11),
                        ),
                      ],
                    ),
                  ),

                  // Reset button
                  GestureDetector(
                    onTap: _clearCode,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.refresh, color: Colors.white54, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Reset',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Run button
                  GestureDetector(
                    onTap: _isRunning ? null : _runCode,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _isRunning ? Colors.grey : color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          _isRunning
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 16,
                                ),
                          const SizedBox(width: 6),
                          Text(
                            _isRunning ? 'Running...' : '▶ Run',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─────────────────────────────────────────
            // CODE EDITOR
            // ─────────────────────────────────────────
            Expanded(
              flex: 6,
              child: Container(
                color: const Color(0xFF1E1E1E),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Line numbers
                    Container(
                      width: 40,
                      color: const Color(0xFF252526),
                      padding: const EdgeInsets.only(top: 12),
                      child: ValueListenableBuilder(
                        valueListenable: _codeController,
                        builder: (context, value, child) {
                          final lineCount =
                              '\n'.allMatches(_codeController.text).length + 1;
                          return Column(
                            children: List.generate(
                              lineCount > 50 ? lineCount : 50,
                              (i) => SizedBox(
                                height: 21,
                                child: Text(
                                  '${i + 1}',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: Colors.white24,
                                    fontSize: 12,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const VerticalDivider(color: Colors.white12, width: 1),

                    // Code input
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: TextField(
                          controller: _codeController,
                          maxLines: null,
                          keyboardType: TextInputType.multiline,
                          style: const TextStyle(
                            color: Color(0xFF9CDCFE),
                            fontFamily: 'monospace',
                            fontSize: 13,
                            height: 1.6,
                          ),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.all(12),
                            border: InputBorder.none,
                            hintText: '// Write your code here...',
                            hintStyle: TextStyle(
                              color: Colors.white24,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ─────────────────────────────────────────
            // DIVIDER — OUTPUT
            // ─────────────────────────────────────────
            Container(
              height: 32,
              color: const Color(0xFF2D2D2D),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.terminal, color: Colors.white38, size: 14),
                  const SizedBox(width: 6),
                  const Text(
                    'OUTPUT',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  if (_output.isNotEmpty)
                    GestureDetector(
                      onTap: _clearOutput,
                      child: const Text(
                        'Clear',
                        style: TextStyle(color: Colors.white24, fontSize: 11),
                      ),
                    ),
                ],
              ),
            ),

            // ─────────────────────────────────────────
            // OUTPUT AREA
            // ─────────────────────────────────────────
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                color: const Color(0xFF0D0D0D),
                padding: const EdgeInsets.all(12),
                child: _output.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.play_circle_outline,
                              color: Colors.white12,
                              size: 32,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Press ▶ Run to see output',
                              style: TextStyle(
                                color: Colors.white24,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        controller: _outputScrollController,
                        child: SelectableText(
                          _output,
                          style: TextStyle(
                            color: _output.contains('❌')
                                ? Colors.red.shade300
                                : Colors.greenAccent,
                            fontFamily: 'monospace',
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
