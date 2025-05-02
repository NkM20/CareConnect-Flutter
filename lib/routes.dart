import 'package:flutter/material.dart';
import 'screens/shared_screens/home_screen.dart';
import 'screens/shared_screens/login_screen.dart';
import 'screens/shared_screens/register_screen.dart';
import 'screens/caregivers_screens/patient_list.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const HomeScreen(),
  '/login': (context) => const LoginScreen(),
  '/register': (context) => const RegisterScreen(),
  '/patients': (context) => const PatientListScreen(),
};
