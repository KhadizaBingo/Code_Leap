class CourseData {
  static Map<String, List<Map<String, dynamic>>> data = {
    // 🏠 HOME (ADDED FOR NAVIGATION SUPPORT)
    'Home': [
      {
        'name': 'Home',
        'sections': ['Dashboard'],
      },
    ],

    // 🐍 PYTHON
    'Python': [
      {
        'name': 'Basics',
        'sections': [
          'Introduction',
          'Applications',
          'Input and Output',
          'Variables',
          'Operators',
        ],
      },
      {
        'name': 'Functions',
        'sections': [
          'Functions',
          'Pass in Functions',
          'Global and Local Variables',
          'Recursion',
        ],
      },
      {
        'name': 'Data Structures',
        'sections': ['Strings', 'Lists', 'Dictionaries', 'Tuples'],
      },
      {
        'name': 'OOP Concepts',
        'sections': ['Python OOP', 'Classes and Objects', 'Inheritance'],
      },
    ],

    // 💻 C LANGUAGE
    'C': [
      {
        'name': 'Basics',
        'sections': [
          'Introduction to C',
          'Structure of C Program',
          'Input and Output',
          'Variables',
          'Operators',
        ],
      },
      {
        'name': 'Control Flow',
        'sections': ['If Else', 'Switch Case', 'Loops', 'Break & Continue'],
      },
      {
        'name': 'Functions',
        'sections': ['Functions in C', 'Function Types', 'Recursion', 'Scope'],
      },
      {
        'name': 'Pointers',
        'sections': [
          'Pointer Basics',
          'Memory Address',
          'Pointer Arithmetic',
          'Arrays & Pointers',
        ],
      },
    ],

    // 🚀 C++
    'C++': [
      {
        'name': 'Basics',
        'sections': [
          'Introduction to C++',
          'Variables',
          'Input Output',
          'Operators',
          'Control Flow',
        ],
      },
      {
        'name': 'OOP',
        'sections': [
          'Classes',
          'Objects',
          'Constructors',
          'Encapsulation',
          'Inheritance',
        ],
      },
      {
        'name': 'Advanced',
        'sections': ['Polymorphism', 'Templates', 'STL', 'Vectors'],
      },
    ],

    // ☕ JAVA
    'Java': [
      {
        'name': 'Basics',
        'sections': [
          'Introduction',
          'Syntax',
          'Variables',
          'Data Types',
          'Operators',
        ],
      },
      {
        'name': 'OOP',
        'sections': [
          'Classes',
          'Objects',
          'Inheritance',
          'Polymorphism',
          'Encapsulation',
        ],
      },
      {
        'name': 'Advanced',
        'sections': [
          'Exception Handling',
          'File Handling',
          'Collections',
          'Threads',
        ],
      },
    ],
  };
}
