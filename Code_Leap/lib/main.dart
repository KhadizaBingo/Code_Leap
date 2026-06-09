import 'package:flutter/material.dart';
import 'package:code_leap/screens/notification_service.dart';
import 'package:code_leap/screens/login_page.dart';
import 'package:code_leap/screens/auth_service.dart';
import 'package:code_leap/screens/main_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'CodeLeap',
      theme: ThemeData(useMaterial3: true),
      home: const SplashScreen(),
    );
  }
}

// ─────────────────────────────
// SPLASH SCREEN
// ─────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final auth = AuthService();

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    final loggedIn = await auth.isLoggedIn();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            loggedIn ? const MainScreen() : const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}