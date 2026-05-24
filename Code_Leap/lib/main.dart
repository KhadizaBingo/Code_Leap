import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:code_leap/screens/notification_service.dart';
import 'package:code_leap/screens/login_page.dart';
import 'package:code_leap/screens/reset_password.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _appLinks = AppLinks();

  @override
  void initState() {
    super.initState();
    _handleDeepLinks();
  }

  void _handleDeepLinks() {
    // Handle link when app is already open
    _appLinks.uriLinkStream.listen((uri) {
      _processLink(uri);
    });

    // Handle link when app opens from closed state
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) _processLink(uri);
    });
  }

  void _processLink(Uri uri) {
    if (uri.scheme == 'codeleap' && uri.host == 'reset-password') {
      final token = uri.queryParameters['token'];
      if (token != null && token.isNotEmpty) {
        // Navigate to reset password page with token pre-filled
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (context) => ResetPasswordPage(token: token),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'CodeLeap',
      theme: ThemeData(
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const LoginPage(),
    );
  }
}
