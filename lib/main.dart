import 'package:flutter/material.dart';
import 'routes.dart';
import 'screens/old_adult_dashboard.dart';
import 'screens/home_screen.dart'; // Added import for HomeScreen
import 'screens/login_screen.dart'; // Added import for LoginScreen
import 'screens/register_screen.dart'; // Import the register screen

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CareConnect',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(), // Added route for the register screen
        '/old_adult_dashboard': (context) => const OldAdultDashboard(),
        // ...other routes...
      },
    );
  }
}
