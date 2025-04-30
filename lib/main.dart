import 'package:flutter/material.dart';
import 'screens/caregivers/caregiver_dashboard.dart';
import 'screens/old_adults/old_adult_dashboard.dart';
import 'screens/common-screens/home_screen.dart';
import 'screens/common-screens/login_screen.dart';
import 'screens/common-screens/register_screen.dart';
import 'screens/common-screens/about_us_screen.dart';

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
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/old_adult_dashboard': (context) => const OldAdultDashboard(),
        '/caregiver_dashboard': (context) => const CaregiverDashboard(),
        '/about_us': (context) => const AboutUsScreen(),
      },
    );
  }
}
