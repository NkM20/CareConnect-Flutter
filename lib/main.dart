import 'package:flutter/material.dart';
import 'routes.dart';
import 'screens/old_adult_dashboard.dart';
import 'screens/home_screen.dart'; // Added import for HomeScreen
import 'screens/login_screen.dart'; // Added import for LoginScreen
import 'screens/register_screen.dart'; // Import the register screen
import 'screens/about_us_screen.dart'; // Import the About Us screen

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
        '/register': (context) => const RegisterScreen(),
        '/old_adult_dashboard': (context) => const OldAdultDashboard(),
        '/about_us': (context) => const AboutUsScreen(), // Added route for About Us
      },
    );
  }
}
