import 'package:flutter/material.dart';

class CaregiverDashboard extends StatelessWidget {
  const CaregiverDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFD9D9D9),
        title: Row(
          children: [
            RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'Care',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  TextSpan(
                    text: 'Connect',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/caregiver_dashboard');
                  },
                  child: Text(
                    'Dashboard',
                    style: TextStyle(
                      color: ModalRoute.of(context)?.settings.name == '/caregiver_dashboard'
                          ? Colors.blue
                          : Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/patients'); // Ensure this matches the route name
                  },
                  child: Text(
                    'Patients',
                    style: TextStyle(
                      color: ModalRoute.of(context)?.settings.name == '/patients'
                          ? Colors.blue
                          : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.black),
            onPressed: () {
              // Handle notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.black),
            onPressed: () {
              // Handle profile
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black), // Logout button
            onPressed: () {
              Navigator.pushNamed(context, '/home_screen'); // Navigate to home_screen
            },
          ),
        ],
      ),
      body: const SizedBox(), // Keep the body blank for now
    );
  }
}
