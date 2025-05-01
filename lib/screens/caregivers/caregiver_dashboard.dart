import 'package:flutter/material.dart';
import 'patient_list.dart'; // Add this import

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
                    // Navigate to Home
                  },
                  child: Text(
                    'Home',
                    style: TextStyle(
                      color: ModalRoute.of(context)?.settings.name == '/home'
                          ? Colors.blue
                          : Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: () {
                    // Navigate to Dashboard
                  },
                  child: Text(
                    'Dashboard',
                    style: TextStyle(
                      color: ModalRoute.of(context)?.settings.name == '/dashboard'
                          ? Colors.blue
                          : Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OldSeniorListScreen(),
                      ),
                    );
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
            const Spacer(), // Ensure links stay centered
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
        ],
      ),
      body: const SizedBox(), // Keep the body blank for now
    );
  }
}
