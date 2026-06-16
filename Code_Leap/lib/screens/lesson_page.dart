import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:code_leap/screens/auth_service.dart';
import 'package:code_leap/screens/lesson_quiz_page.dart';
import 'package:code_leap/screens/code_practice_page.dart';

class LessonPage extends StatefulWidget {
  final int lessonId;
  final String lessonTitle;

  const LessonPage({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  final AuthService _authService = AuthService();
  bool _isCompleting = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _saveCurrentLesson();
  }

  Future<void> _saveCurrentLesson() async {
    try {
      await _authService.saveCurrentLesson(widget.lessonId);
    } catch (e) {
      print("Save current lesson error: $e");
    }
  }

  // ─────────────────────────────────────────
  // DETECT LANGUAGE
  // ─────────────────────────────────────────
  String _detectLanguage() {
    final t = widget.lessonTitle.toLowerCase();

    // C++ — check BEFORE C
    if (t.contains('c++') ||
        t.contains('template') ||
        t.contains('vector') ||
        t.contains('stl') ||
        t.contains('polymorphism') ||
        t.contains('constructor') ||
        t.contains('encapsulation') ||
        t.contains('input output')) {
      return 'cpp';
    }

    // Java
    if (t.contains('java') ||
        t.contains('thread') ||
        t.contains('collection') ||
        t.contains('exception') ||
        t.contains('syntax') ||
        t.contains('data type') ||
        t.contains('file handling')) {
      return 'java';
    }

    // C — check AFTER C++
    if (t.contains('pointer') ||
        t.contains('memory') ||
        t.contains('struct') ||
        t.contains('malloc') ||
        t.contains('structure of c') ||
        t.contains('introduction to c') ||
        t.contains('functions in c') ||
        t.contains('function types') ||
        t.contains('if else') ||
        t.contains('switch case') ||
        t.contains('loops') ||
        t.contains('break') ||
        t.contains('scope')) {
      return 'c';
    }

    // Python default
    return 'python';
  }

  String _getLanguageIcon() {
    switch (_detectLanguage()) {
      case 'cpp':
        return '🔧';
      case 'java':
        return '☕';
      case 'c':
        return '⚙️';
      default:
        return '🐍';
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

  // ─────────────────────────────────────────
  // LESSON CONTENT
  // ─────────────────────────────────────────
  List<Map<String, dynamic>> _getContentSections() {
    final title = widget.lessonTitle.trim();

    final Map<String, List<Map<String, dynamic>>> lessonContent = {
      // ══════════════════════════════════════
      // PYTHON LESSONS
      // ══════════════════════════════════════
      'Introduction': [
        {
          'title': 'What is Python?',
          'content':
              'Python is a high-level, beginner-friendly programming language created by Guido van Rossum in 1991. It is used in web development, data science, AI, and automation.',
          'code': null,
        },
        {
          'title': 'Your First Program',
          'content':
              'Every Python program starts with simple statements. No need for classes or main functions.',
          'code': 'print("Hello, World!")\nprint("Welcome to Python!")',
        },
        {
          'title': 'Why Python?',
          'content':
              'Python has simple syntax similar to English. It runs on all platforms and has a huge library ecosystem.',
          'code':
              '# This is a comment\nname = "CodeLeap"\nprint("Hello from", name)',
        },
      ],

      'Applications': [
        {
          'title': 'What is Python Used For?',
          'content':
              'Python is one of the most versatile languages. Here are the main areas where Python shines.',
          'code': null,
        },
        {
          'title': 'Web Development',
          'content':
              'Python powers many websites using frameworks like Django and Flask.',
          'code':
              '# Django example\n# pip install django\n# django-admin startproject mysite',
        },
        {
          'title': 'Data Science & AI',
          'content':
              'Python is the number one language for data science, machine learning, and artificial intelligence.',
          'code':
              '# Popular libraries\nimport numpy as np\nimport pandas as pd\nimport matplotlib.pyplot as plt',
        },
        {
          'title': 'Automation',
          'content':
              'Python can automate repetitive tasks like file management, web scraping, and sending emails.',
          'code':
              '# Rename files automatically\nimport os\nfor file in os.listdir("."):\n    print(file)',
        },
      ],

      'Input and Output': [
        {
          'title': 'Output with print()',
          'content':
              'The print() function displays text and values on the screen.',
          'code': 'print("Hello")\nprint("Number:", 42)\nprint("Sum:", 5 + 3)',
        },
        {
          'title': 'Input with input()',
          'content':
              'The input() function reads text from the user. It always returns a string.',
          'code': 'name = input("Enter your name: ")\nprint("Hello,", name)',
        },
        {
          'title': 'Formatting Output',
          'content': 'You can format output using f-strings.',
          'code':
              'age = 20\nname = "Alice"\nprint(f"My name is {name} and I am {age} years old.")',
        },
      ],

      'Variables': [
        {
          'title': 'What are Variables?',
          'content':
              'Variables are containers for storing data values. In Python, you create a variable by assigning a value to a name.',
          'code':
              'x = 10\nname = "Python"\nis_fun = True\nprint(x, name, is_fun)',
        },
        {
          'title': 'Variable Rules',
          'content':
              'Variable names must start with a letter or underscore. They cannot start with a number.',
          'code':
              '# Valid\nmy_var = 5\n_name = "hi"\nvar1 = 10\n\n# Invalid\n# 1var = 5\n# my var = 5',
        },
        {
          'title': 'Multiple Assignment',
          'content':
              'Python allows assigning values to multiple variables in one line.',
          'code':
              'x, y, z = 1, 2, 3\nprint(x, y, z)\n\na = b = c = 0\nprint(a, b, c)',
        },
      ],

      'Operators': [
        {
          'title': 'Arithmetic Operators',
          'content':
              'Arithmetic operators perform mathematical operations on numbers.',
          'code':
              'x = 10\ny = 3\nprint(x + y)   # 13\nprint(x - y)   # 7\nprint(x * y)   # 30\nprint(x / y)   # 3.33\nprint(x // y)  # 3\nprint(x % y)   # 1\nprint(x ** y)  # 1000',
        },
        {
          'title': 'Comparison Operators',
          'content':
              'Comparison operators compare values and return True or False.',
          'code':
              'print(5 > 3)   # True\nprint(5 < 3)   # False\nprint(5 == 5)  # True\nprint(5 != 3)  # True',
        },
        {
          'title': 'Logical Operators',
          'content': 'Logical operators combine multiple conditions.',
          'code':
              'x = 5\nprint(x > 3 and x < 10)  # True\nprint(x < 3 or x > 1)   # True\nprint(not x > 3)         # False',
        },
      ],

      'Functions': [
        {
          'title': 'What is a Function?',
          'content':
              'A function is a reusable block of code. Use the def keyword to define one.',
          'code': 'def greet():\n    print("Hello, World!")\n\ngreet()',
        },
        {
          'title': 'Functions with Parameters',
          'content':
              'Functions can accept parameters to work with different data.',
          'code':
              'def greet(name):\n    print(f"Hello, {name}!")\n\ngreet("Alice")\ngreet("Bob")',
        },
        {
          'title': 'Return Values',
          'content': 'Functions can return values using the return keyword.',
          'code':
              'def add(a, b):\n    return a + b\n\nresult = add(3, 5)\nprint(result)  # 8',
        },
      ],

      'Pass in Functions': [
        {
          'title': 'Passing Arguments',
          'content': 'You can pass data into functions using arguments.',
          'code':
              'def multiply(x, y):\n    return x * y\n\nprint(multiply(4, 5))  # 20',
        },
        {
          'title': 'Default Parameters',
          'content': 'You can set default values for parameters.',
          'code':
              'def greet(name="World"):\n    print(f"Hello, {name}!")\n\ngreet()         # Hello, World!\ngreet("Alice")  # Hello, Alice!',
        },
        {
          'title': 'Keyword Arguments',
          'content': 'You can pass arguments by name, in any order.',
          'code':
              'def person(name, age):\n    print(f"{name} is {age} years old")\n\nperson(age=25, name="Bob")',
        },
      ],

      'Global and Local Variables': [
        {
          'title': 'Local Variables',
          'content':
              'A local variable is defined inside a function and can only be used there.',
          'code':
              'def my_func():\n    x = 10  # local\n    print(x)\n\nmy_func()\n# print(x)  # Error!',
        },
        {
          'title': 'Global Variables',
          'content': 'A global variable is defined outside all functions.',
          'code':
              'x = 100  # global\n\ndef my_func():\n    print(x)  # accessible\n\nmy_func()\nprint(x)',
        },
        {
          'title': 'The global Keyword',
          'content':
              'Use the global keyword to modify a global variable inside a function.',
          'code':
              'count = 0\n\ndef increment():\n    global count\n    count += 1\n\nincrement()\nincrement()\nprint(count)  # 2',
        },
      ],

      'Recursion': [
        {
          'title': 'What is Recursion?',
          'content':
              'Recursion is when a function calls itself. Every recursive function must have a base case.',
          'code':
              'def countdown(n):\n    if n == 0:\n        print("Done!")\n    else:\n        print(n)\n        countdown(n - 1)\n\ncountdown(5)',
        },
        {
          'title': 'Factorial Example',
          'content': 'factorial(5) = 5 × 4 × 3 × 2 × 1 = 120.',
          'code':
              'def factorial(n):\n    if n == 1:\n        return 1\n    return n * factorial(n - 1)\n\nprint(factorial(5))  # 120',
        },
        {
          'title': 'Fibonacci Example',
          'content': 'The Fibonacci sequence is a classic recursion example.',
          'code':
              'def fib(n):\n    if n <= 1:\n        return n\n    return fib(n-1) + fib(n-2)\n\nfor i in range(8):\n    print(fib(i), end=" ")\n# 0 1 1 2 3 5 8 13',
        },
      ],

      'Strings': [
        {
          'title': 'What are Strings?',
          'content': 'Strings are sequences of characters enclosed in quotes.',
          'code':
              's1 = "Hello"\ns2 = \'World\'\nprint(s1 + " " + s2)\nprint(len(s1))',
        },
        {
          'title': 'String Methods',
          'content': 'Python has many built-in string methods.',
          'code':
              'text = "hello world"\nprint(text.upper())\nprint(text.capitalize())\nprint(text.replace("world", "Python"))',
        },
        {
          'title': 'String Slicing',
          'content': 'You can access parts of a string using slicing.',
          'code':
              'text = "Python"\nprint(text[0])     # P\nprint(text[-1])    # n\nprint(text[0:3])   # Pyt\nprint(text[::-1])  # nohtyP',
        },
      ],

      'Lists': [
        {
          'title': 'What are Lists?',
          'content': 'Lists store multiple items in a single variable.',
          'code':
              'fruits = ["apple", "banana", "cherry"]\nprint(fruits)\nprint(fruits[0])\nprint(len(fruits))',
        },
        {
          'title': 'List Methods',
          'content': 'Lists have many useful methods.',
          'code':
              'nums = [3, 1, 4, 1, 5]\nnums.append(9)\nnums.remove(1)\nnums.sort()\nprint(nums)',
        },
        {
          'title': 'List Comprehension',
          'content':
              'List comprehension provides a shorter way to create lists.',
          'code':
              'squares = [x**2 for x in range(6)]\nprint(squares)\n\nevens = [x for x in range(10) if x % 2 == 0]\nprint(evens)',
        },
      ],

      'Dictionaries': [
        {
          'title': 'What are Dictionaries?',
          'content': 'Dictionaries store data in key-value pairs.',
          'code':
              'person = {\n    "name": "Alice",\n    "age": 25,\n    "city": "NY"\n}\nprint(person["name"])',
        },
        {
          'title': 'Dictionary Methods',
          'content':
              'Dictionaries have methods to access keys, values, and items.',
          'code':
              'd = {"a": 1, "b": 2, "c": 3}\nprint(d.keys())\nprint(d.values())\nprint(d.items())',
        },
        {
          'title': 'Adding & Updating',
          'content': 'You can add new key-value pairs or update existing ones.',
          'code':
              'person = {"name": "Bob"}\nperson["age"] = 30\nperson["name"] = "Alice"\nprint(person)',
        },
      ],

      'Tuples': [
        {
          'title': 'What are Tuples?',
          'content':
              'Tuples are like lists but immutable — you cannot change them.',
          'code': 't = (1, 2, 3)\nprint(t)\nprint(t[0])\nprint(len(t))',
        },
        {
          'title': 'Why Use Tuples?',
          'content':
              'Use tuples when data should not change, like coordinates or RGB colors.',
          'code':
              'point = (10, 20)\ncolor = (255, 128, 0)\nprint(point)\nprint(color)',
        },
        {
          'title': 'Tuple Unpacking',
          'content': 'You can unpack tuple values into separate variables.',
          'code':
              'coords = (4, 7)\nx, y = coords\nprint(x)  # 4\nprint(y)  # 7',
        },
      ],

      'Python OOP': [
        {
          'title': 'What is OOP?',
          'content':
              'Object Oriented Programming organizes code into objects and classes. The four pillars: Encapsulation, Inheritance, Polymorphism, Abstraction.',
          'code': null,
        },
        {
          'title': 'Why OOP?',
          'content': 'OOP makes code more organized and reusable.',
          'code':
              '# Without OOP\nname1 = "Alice"\nage1 = 25\n\n# With OOP\nclass Person:\n    def __init__(self, name, age):\n        self.name = name\n        self.age = age',
        },
      ],

      'Classes and Objects': [
        {
          'title': 'Creating a Class',
          'content':
              'A class is a blueprint. Use the class keyword to define one.',
          'code':
              'class Dog:\n    def __init__(self, name, breed):\n        self.name = name\n        self.breed = breed\n\n    def bark(self):\n        print(f"{self.name} says: Woof!")',
        },
        {
          'title': 'Creating Objects',
          'content': 'An object is an instance of a class.',
          'code':
              'my_dog = Dog("Rex", "Labrador")\nmy_dog.bark()\nprint(my_dog.name)\nprint(my_dog.breed)',
        },
      ],

      'Inheritance': [
        {
          'title': 'What is Inheritance?',
          'content':
              'Inheritance allows a class to reuse properties from another class.',
          'code':
              'class Animal:\n    def __init__(self, name):\n        self.name = name\n\n    def speak(self):\n        print("Some sound")\n\nclass Dog(Animal):\n    def speak(self):\n        print(f"{self.name} says: Woof!")',
        },
        {
          'title': 'Using Inherited Class',
          'content':
              'The child class gets all methods from the parent and can override them.',
          'code': 'dog = Dog("Rex")\ndog.speak()\nprint(dog.name)',
        },
      ],

      // ══════════════════════════════════════
      // C LESSONS
      // ══════════════════════════════════════
      'Introduction to C': [
        {
          'title': 'What is C?',
          'content':
              'C is a general-purpose programming language developed in 1972. It is fast and provides low-level memory access.',
          'code': null,
        },
        {
          'title': 'Hello World in C',
          'content': 'Every C program starts with the main() function.',
          'code':
              '#include <stdio.h>\n\nint main() {\n    printf("Hello, World!\\n");\n    return 0;\n}',
        },
        {
          'title': 'Why Learn C?',
          'content':
              'C is the foundation of many languages including Python, Java, and C++.',
          'code':
              '// C is used in:\n// - Operating Systems (Linux)\n// - Embedded Systems\n// - Game Engines\n// - Compilers',
        },
      ],

      'Structure of C Program': [
        {
          'title': 'Parts of a C Program',
          'content':
              'A C program has four main parts: preprocessor directives, main function, declarations, and statements.',
          'code':
              '// 1. Preprocessor\n#include <stdio.h>\n\n// 2. Main function\nint main() {\n    // 3. Declaration\n    int x = 5;\n    // 4. Statement\n    printf("%d\\n", x);\n    return 0;\n}',
        },
        {
          'title': 'Preprocessor Directives',
          'content':
              '#include adds header files. stdio.h provides printf and scanf.',
          'code':
              '#include <stdio.h>   // input/output\n#include <math.h>    // math functions\n#include <string.h>  // string functions',
        },
      ],

      'If Else': [
        {
          'title': 'If Statement',
          'content':
              'The if statement executes code only if the condition is true.',
          'code': 'int age = 18;\nif (age >= 18) {\n    printf("Adult\\n");\n}',
        },
        {
          'title': 'If-Else Statement',
          'content': 'The else block executes when the if condition is false.',
          'code':
              'int score = 75;\nif (score >= 60) {\n    printf("Pass\\n");\n} else {\n    printf("Fail\\n");\n}',
        },
        {
          'title': 'Else-If Ladder',
          'content': 'Use else-if to check multiple conditions.',
          'code':
              'int mark = 85;\nif (mark >= 90) {\n    printf("A\\n");\n} else if (mark >= 80) {\n    printf("B\\n");\n} else {\n    printf("F\\n");\n}',
        },
      ],

      'Switch Case': [
        {
          'title': 'Switch Statement',
          'content':
              'Switch is used when you have multiple fixed values to compare.',
          'code':
              'int day = 3;\nswitch (day) {\n    case 1: printf("Monday\\n"); break;\n    case 2: printf("Tuesday\\n"); break;\n    case 3: printf("Wednesday\\n"); break;\n    default: printf("Other\\n");\n}',
        },
        {
          'title': 'Break Statement',
          'content': 'Without break, execution falls through to the next case.',
          'code':
              'int x = 2;\nswitch (x) {\n    case 1:\n    case 2:\n        printf("1 or 2\\n");\n        break;\n    case 3:\n        printf("3\\n");\n        break;\n}',
        },
      ],

      'Loops': [
        {
          'title': 'For Loop',
          'content':
              'The for loop repeats a block of code a fixed number of times.',
          'code': 'for (int i = 0; i < 5; i++) {\n    printf("%d\\n", i);\n}',
        },
        {
          'title': 'While Loop',
          'content': 'The while loop repeats as long as the condition is true.',
          'code':
              'int i = 0;\nwhile (i < 5) {\n    printf("%d\\n", i);\n    i++;\n}',
        },
        {
          'title': 'Do-While Loop',
          'content':
              'The do-while loop runs at least once before checking the condition.',
          'code':
              'int i = 0;\ndo {\n    printf("%d\\n", i);\n    i++;\n} while (i < 5);',
        },
      ],

      'Break & Continue': [
        {
          'title': 'Break Statement',
          'content': 'Break exits the loop immediately.',
          'code':
              'for (int i = 0; i < 10; i++) {\n    if (i == 5) break;\n    printf("%d\\n", i);\n}',
        },
        {
          'title': 'Continue Statement',
          'content':
              'Continue skips the current iteration and moves to the next.',
          'code':
              'for (int i = 0; i < 10; i++) {\n    if (i % 2 == 0) continue;\n    printf("%d\\n", i);\n}',
        },
      ],

      'Functions in C': [
        {
          'title': 'Declaring a Function',
          'content': 'Functions in C must be declared before they are used.',
          'code':
              'int add(int a, int b);\n\nint main() {\n    int result = add(3, 5);\n    printf("%d\\n", result);\n    return 0;\n}\n\nint add(int a, int b) {\n    return a + b;\n}',
        },
        {
          'title': 'Void Functions',
          'content': 'Void functions do not return a value.',
          'code':
              'void greet(char name[]) {\n    printf("Hello, %s!\\n", name);\n}\n\nint main() {\n    greet("Alice");\n    return 0;\n}',
        },
      ],

      'Function Types': [
        {
          'title': 'No Return, No Parameters',
          'content': 'The simplest type of function.',
          'code':
              'void printLine() {\n    printf("----------\\n");\n}\n\nint main() {\n    printLine();\n    return 0;\n}',
        },
        {
          'title': 'With Return Value',
          'content': 'Functions can return a value of any data type.',
          'code':
              'float circle_area(float r) {\n    return 3.14 * r * r;\n}\n\nint main() {\n    printf("%.2f\\n", circle_area(5.0));\n    return 0;\n}',
        },
      ],

      'Scope': [
        {
          'title': 'Local Scope',
          'content': 'Variables declared inside a function are local.',
          'code':
              'void myFunc() {\n    int x = 10;\n    printf("%d\\n", x);\n}',
        },
        {
          'title': 'Global Scope',
          'content': 'Variables declared outside all functions are global.',
          'code':
              'int count = 0;\n\nvoid increment() {\n    count++;\n}\n\nint main() {\n    increment();\n    increment();\n    printf("%d\\n", count);\n    return 0;\n}',
        },
      ],

      'Pointer Basics': [
        {
          'title': 'What is a Pointer?',
          'content': 'A pointer stores the memory address of another variable.',
          'code':
              'int x = 10;\nint *p = &x;\n\nprintf("Value: %d\\n", x);\nprintf("Address: %p\\n", p);\nprintf("Via pointer: %d\\n", *p);',
        },
        {
          'title': 'Dereferencing',
          'content': 'Use * to access the value at the memory address.',
          'code':
              'int x = 42;\nint *p = &x;\n\n*p = 100;\nprintf("%d\\n", x);  // 100',
        },
      ],

      'Memory Address': [
        {
          'title': 'How Memory Works',
          'content': 'Every variable is stored at a specific memory address.',
          'code':
              'int a = 5;\nfloat b = 3.14;\nchar c = \'X\';\n\nprintf("a at: %p\\n", &a);\nprintf("b at: %p\\n", &b);\nprintf("c at: %p\\n", &c);',
        },
      ],

      'Pointer Arithmetic': [
        {
          'title': 'Incrementing a Pointer',
          'content':
              'When you increment a pointer, it moves to the next memory location.',
          'code':
              'int arr[] = {10, 20, 30};\nint *p = arr;\n\nprintf("%d\\n", *p);    // 10\np++;\nprintf("%d\\n", *p);    // 20\np++;\nprintf("%d\\n", *p);    // 30',
        },
      ],

      'Arrays & Pointers': [
        {
          'title': 'Arrays and Pointers',
          'content': 'In C, the array name is a pointer to the first element.',
          'code':
              'int arr[] = {10, 20, 30};\nint *p = arr;\n\nprintf("%d\\n", arr[0]);\nprintf("%d\\n", *p);\nprintf("%d\\n", *(p+1));',
        },
        {
          'title': 'Traversing Array with Pointer',
          'content': 'You can loop through an array using a pointer.',
          'code':
              'int arr[] = {1, 2, 3, 4, 5};\nint *p = arr;\n\nfor (int i = 0; i < 5; i++) {\n    printf("%d\\n", *(p + i));\n}',
        },
      ],

      // ══════════════════════════════════════
      // C++ LESSONS
      // ══════════════════════════════════════
      'Introduction to C++': [
        {
          'title': 'What is C++?',
          'content':
              'C++ is an extension of C created by Bjarne Stroustrup. It adds object-oriented features.',
          'code': null,
        },
        {
          'title': 'Hello World in C++',
          'content': 'C++ uses cout for output instead of printf.',
          'code':
              '#include <iostream>\nusing namespace std;\n\nint main() {\n    cout << "Hello, World!" << endl;\n    return 0;\n}',
        },
      ],

      'Input Output': [
        {
          'title': 'cout — Output',
          'content': 'cout is used to print output.',
          'code':
              '#include <iostream>\nusing namespace std;\n\nint main() {\n    cout << "Hello" << endl;\n    cout << "Value: " << 42 << endl;\n    return 0;\n}',
        },
        {
          'title': 'cin — Input',
          'content': 'cin is used to get input from the user.',
          'code':
              '#include <iostream>\nusing namespace std;\n\nint main() {\n    string name;\n    cout << "Enter name: ";\n    cin >> name;\n    cout << "Hello, " << name << endl;\n    return 0;\n}',
        },
      ],

      'Control Flow': [
        {
          'title': 'If-Else in C++',
          'content': 'C++ if-else works exactly like C.',
          'code':
              'int x = 10;\nif (x > 5) {\n    cout << "Greater" << endl;\n} else {\n    cout << "Smaller" << endl;\n}',
        },
        {
          'title': 'For Loop in C++',
          'content': 'C++ supports traditional and range-based for loops.',
          'code':
              '// Traditional\nfor (int i = 0; i < 5; i++) {\n    cout << i << endl;\n}\n\n// Range-based\nvector<int> nums = {1, 2, 3};\nfor (int n : nums) {\n    cout << n << endl;\n}',
        },
      ],

      'Classes': [
        {
          'title': 'What is a Class?',
          'content':
              'A class groups data (attributes) and functions (methods) together.',
          'code':
              'class Car {\npublic:\n    string brand;\n    int year;\n\n    void display() {\n        cout << brand << " " << year << endl;\n    }\n};',
        },
        {
          'title': 'Access Modifiers',
          'content':
              'public members are accessible from outside. private members are only inside.',
          'code':
              'class Person {\nprivate:\n    int age;\npublic:\n    string name;\n    void setAge(int a) { age = a; }\n    int getAge() { return age; }\n};',
        },
      ],

      'Objects': [
        {
          'title': 'Creating Objects',
          'content':
              'Create an object by declaring a variable of the class type.',
          'code':
              'Car myCar;\nmyCar.brand = "Toyota";\nmyCar.year = 2023;\nmyCar.display();',
        },
      ],

      'Constructors': [
        {
          'title': 'What is a Constructor?',
          'content':
              'A constructor is called automatically when an object is created.',
          'code':
              'class Student {\npublic:\n    string name;\n    int grade;\n\n    Student(string n, int g) {\n        name = n;\n        grade = g;\n    }\n};\n\nStudent s("Alice", 10);\ncout << s.name << endl;',
        },
      ],

      'Encapsulation': [
        {
          'title': 'What is Encapsulation?',
          'content':
              'Encapsulation hides data using private variables and provides getters/setters.',
          'code':
              'class BankAccount {\nprivate:\n    double balance;\npublic:\n    BankAccount(double b) { balance = b; }\n    double getBalance() { return balance; }\n    void deposit(double amount) { balance += amount; }\n};',
        },
      ],

      'Polymorphism': [
        {
          'title': 'What is Polymorphism?',
          'content':
              'Polymorphism means "many forms". The same function can behave differently.',
          'code':
              'class Shape {\npublic:\n    virtual void draw() {\n        cout << "Drawing shape" << endl;\n    }\n};\n\nclass Circle : public Shape {\npublic:\n    void draw() override {\n        cout << "Drawing circle" << endl;\n    }\n};',
        },
      ],

      'Templates': [
        {
          'title': 'Function Templates',
          'content':
              'Templates allow you to write a function that works with any data type.',
          'code':
              'template <typename T>\nT maximum(T a, T b) {\n    return (a > b) ? a : b;\n}\n\ncout << maximum(3, 7) << endl;\ncout << maximum(3.5, 2.1) << endl;',
        },
      ],

      'STL': [
        {
          'title': 'Standard Template Library',
          'content':
              'The STL provides ready-to-use data structures and algorithms.',
          'code':
              '#include <vector>\n#include <algorithm>\nusing namespace std;\n\nvector<int> v = {5, 2, 8, 1, 9};\nsort(v.begin(), v.end());\nfor (int x : v) cout << x << " ";\n// 1 2 5 8 9',
        },
      ],

      'Vectors': [
        {
          'title': 'What is a Vector?',
          'content':
              'A vector is a dynamic array that can grow and shrink automatically.',
          'code':
              '#include <vector>\nusing namespace std;\n\nvector<int> v;\nv.push_back(10);\nv.push_back(20);\nv.push_back(30);\n\nfor (int x : v) cout << x << " ";',
        },
      ],

      // ══════════════════════════════════════
      // JAVA LESSONS
      // ══════════════════════════════════════
      'Syntax': [
        {
          'title': 'Java Syntax Basics',
          'content':
              'Every Java program must have a class. Statements end with semicolons.',
          'code':
              'public class Main {\n    public static void main(String[] args) {\n        System.out.println("Hello, Java!");\n    }\n}',
        },
        {
          'title': 'Comments in Java',
          'content': 'Java supports single-line and multi-line comments.',
          'code':
              '// Single-line comment\n\n/*\n   Multi-line comment\n*/\n\nSystem.out.println("Hello!");',
        },
      ],

      'Data Types': [
        {
          'title': 'Primitive Data Types',
          'content': 'Java has 8 primitive data types.',
          'code':
              'int age = 25;\ndouble price = 9.99;\nboolean isJavaFun = true;\nchar grade = \'A\';\nbyte b = 100;\nlong bigNum = 123456789L;',
        },
        {
          'title': 'Non-Primitive Types',
          'content': 'Non-primitive types include String, Arrays, and Classes.',
          'code':
              'String name = "Alice";\nint[] numbers = {1, 2, 3, 4, 5};\nSystem.out.println(name.length());',
        },
      ],

      'Exception Handling': [
        {
          'title': 'Try-Catch Block',
          'content': 'Use try-catch to handle runtime errors gracefully.',
          'code':
              'try {\n    int result = 10 / 0;\n} catch (ArithmeticException e) {\n    System.out.println("Error: " + e.getMessage());\n} finally {\n    System.out.println("Always runs");\n}',
        },
      ],

      'File Handling': [
        {
          'title': 'Writing to a File',
          'content': 'Use FileWriter to write data to a file.',
          'code':
              'import java.io.FileWriter;\n\ntry {\n    FileWriter fw = new FileWriter("output.txt");\n    fw.write("Hello, File!");\n    fw.close();\n} catch (Exception e) {\n    System.out.println(e);\n}',
        },
      ],

      'Collections': [
        {
          'title': 'ArrayList',
          'content': 'ArrayList is a resizable array.',
          'code':
              'import java.util.ArrayList;\n\nArrayList<String> list = new ArrayList<>();\nlist.add("Apple");\nlist.add("Banana");\nlist.add("Cherry");\nSystem.out.println(list);',
        },
        {
          'title': 'HashMap',
          'content': 'HashMap stores key-value pairs.',
          'code':
              'import java.util.HashMap;\n\nHashMap<String, Integer> map = new HashMap<>();\nmap.put("Alice", 90);\nmap.put("Bob", 85);\nSystem.out.println(map.get("Alice"));',
        },
      ],

      'Threads': [
        {
          'title': 'Creating a Thread',
          'content':
              'Java supports multithreading — running multiple tasks concurrently.',
          'code':
              'class MyThread extends Thread {\n    public void run() {\n        System.out.println("Thread running!");\n    }\n}\n\nMyThread t = new MyThread();\nt.start();',
        },
      ],
    };

    if (lessonContent.containsKey(title)) {
      return lessonContent[title]!;
    }

    // Fallback
    return [
      {
        'title': title,
        'content':
            'Welcome to the $title lesson. Learn the key concepts step by step.',
        'code': null,
      },
      {
        'title': 'Key Concepts',
        'content': 'This lesson covers important topics related to $title.',
        'code': '// Practice $title here\n// Write your code below',
      },
      {
        'title': 'Practice',
        'content': 'Apply what you have learned. Try writing code on your own!',
        'code': null,
      },
    ];
  }

  // ─────────────────────────────────────────
  // COMPLETE LESSON
  // ─────────────────────────────────────────
  Future<void> _completeLesson() async {
    setState(() => _isCompleting = true);
    try {
      final token = await _authService.getAccessToken();
      final res = await http.post(
        Uri.parse('${AuthService.baseUrl}/lesson/${widget.lessonId}/complete/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final alreadyCompleted = data['already_completed'] ?? false;
        final xpEarned = data['xp_earned'] ?? 0;

        if (mounted) {
          setState(() {
            _isCompleting = false;
            _completed = true;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                alreadyCompleted
                    ? "✅ Already completed — no XP awarded again"
                    : "🎉 Lesson completed! +$xpEarned XP earned!",
              ),
              backgroundColor: alreadyCompleted ? Colors.orange : Colors.green,
            ),
          );

          await Future.delayed(const Duration(milliseconds: 800));

          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => LessonQuizPage(
                  lessonId: widget.lessonId,
                  lessonTitle: widget.lessonTitle,
                ),
              ),
            );
          }
        }
      } else {
        if (mounted) {
          setState(() => _isCompleting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Something went wrong. Try again."),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error: $e');
      if (mounted) setState(() => _isCompleting = false);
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
            // ─────────────────────────────────────────
            // TOP BAR
            // ─────────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  // Language icon
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFB7D46D),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        _getLanguageIcon(),
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Title
                  Expanded(
                    child: Text(
                      widget.lessonTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Code Practice icon button
                  IconButton(
                    onPressed: _openCodePractice,
                    tooltip: 'Code Practice',
                    icon: const Icon(
                      Icons.terminal,
                      color: Color(0xFFB7D46D),
                      size: 22,
                    ),
                  ),

                  // Home button
                  IconButton(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    icon: const Icon(Icons.home, color: Colors.black87),
                  ),

                  // Back button
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 14,
                      color: Colors.black54,
                    ),
                    label: const Text(
                      "Back",
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: Color(0xFFEEEEEE)),

            // ─────────────────────────────────────────
            // SCROLLABLE CONTENT
            // ─────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Learn the fundamentals step by step",
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    ...sections.map(
                      (section) => _buildSection(
                        title: section['title'],
                        content: section['content'],
                        code: section['code'],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // ─────────────────────────────────────────
            // BOTTOM BUTTONS
            // ─────────────────────────────────────────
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
              child: Row(
                children: [
                  // Code Practice button
                  SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: _openCodePractice,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFFB7D46D),
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.terminal,
                            color: Color(0xFFB7D46D),
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text("💻", style: TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Start Exam button
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isCompleting ? null : _completeLesson,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF02021A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isCompleting
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _completed ? "✅ Completed!" : "Start Exam",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Color(0xFFB7D46D),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (!_completed) ...[
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.arrow_forward,
                                      color: Color(0xFFB7D46D),
                                      size: 18,
                                    ),
                                  ],
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // SECTION BUILDER
  // ─────────────────────────────────────────
  Widget _buildSection({
    required String title,
    required String content,
    String? code,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          content,
          style: const TextStyle(
            fontSize: 14,
            height: 1.7,
            color: Colors.black87,
          ),
        ),
        if (code != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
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
          ),
        ],
        const SizedBox(height: 28),
      ],
    );
  }
}
