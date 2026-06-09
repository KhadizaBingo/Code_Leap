import 'package:flutter/material.dart';
import 'package:code_leap/screens/home_page.dart';

class PreferencePage extends StatefulWidget {
  const PreferencePage({super.key});

  @override
  State<PreferencePage> createState() => _PreferencePageState();
}

class _PreferencePageState extends State<PreferencePage> {
  String? selected;
  String? suggestion;
  bool showRecommendation = false;

  final Map<String, String> _languageIcons = {
    'Python': '🐍',
    'Java': '⚡️',
    'C': '🌪️',
    'C++': '🤖',
    'Advanced Java': '☕',
  };

  String getSuggestion(String answer) {
    switch (answer) {
      case "I'm new":
        return "Python";
      case "Python":
        return "C++";
      case "C":
        return "C++";
      case "C++":
        return "Java";
      case "Java":
        return "Advanced Java";
      default:
        return "Python";
    }
  }

  void _startLearning() {
    if (suggestion == null) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(username: 'User'),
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isSelected ? const Color(0xFFB7D46D) : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.check_circle
                  : Icons.circle_outlined,
              color: isSelected
                  ? const Color(0xFFB7D46D)
                  : Colors.grey,
            ),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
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
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 10,
                left: 10,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),

              Center(
                child: SingleChildScrollView(
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Quick Question",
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
                              ),
                              child: const Text("Continue"),
                            ),
                          ),

                        if (showRecommendation)
                          Column(
                            children: [
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Text(
                                    _languageIcons[suggestion] ?? '📘',
                                    style: const TextStyle(fontSize: 32),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    suggestion ?? '',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),

                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: _startLearning,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        const Color(0xFF02021A),
                                  ),
                                  child: const Text(
                                    "Start Learning",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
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