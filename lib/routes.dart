import 'package:flutter/material.dart';
import 'screens/shared_screens/home_screen.dart';
import 'screens/shared_screens/login_screen.dart';
import 'screens/shared_screens/register_screen.dart';
import 'screens/caregivers_screens/manage_patients.dart';
import 'screens/old_adults_screens/manage_caregivers.dart'; 
import 'screens/old_adults_screens/medication_screen.dart'; 

final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const HomeScreen(),
  '/login': (context) => const LoginScreen(),
  '/register': (context) => const RegisterScreen(),
  '/patients': (context) => const PatientListScreen(),
  '/manage_caregivers': (context) => const ManageCaregiversScreen(),
  '/medication': (context) => const MedicationScreen(),
};
