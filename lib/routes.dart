import 'package:flutter/material.dart';
import 'screens/common-screens/home_screen.dart';
import 'screens/common-screens/login_screen.dart';
import 'screens/common-screens/register_screen.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const HomeScreen(),
  '/login': (context) => const LoginScreen(),
  '/register': (context) => const RegisterScreen(),
};
