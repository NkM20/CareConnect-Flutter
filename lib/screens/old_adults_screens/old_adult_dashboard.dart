import 'package:flutter/material.dart';

class OldAdultDashboard extends StatelessWidget {
  const OldAdultDashboard({super.key});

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
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/old_adult_dashboard');
              },
              child: Text(
                'Dashboard',
                style: TextStyle(
                  color: ModalRoute.of(context)?.settings.name == '/old_adult_dashboard'
                      ? Colors.blue
                      : Colors.black,
                ),
              ),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/manage_caregivers');
              },
              child: Text(
                'Caregivers',
                style: TextStyle(
                  color: ModalRoute.of(context)?.settings.name == '/caregiver_dashboard'
                      ? Colors.blue
                      : Colors.black,
                ),
              ),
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
              Navigator.pushNamed(context, '/profile'); // Navigate to profile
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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0), // Add left and right margins
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.brown.shade300,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: const Text(
                'Good Morning, John!',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
                  double spacing = constraints.maxWidth > 600 ? 16.0 : 12.0;

                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    children: [
                      _buildDashboardButton(
                        color: Colors.green.shade200,
                        icon: Icons.check_circle,
                        label: 'Check-In',
                        onPressed: () {
                          // Handle Check-In action
                        },
                      ),
                      _buildDashboardButton(
                        color: Colors.blue.shade200,
                        icon: Icons.medication,
                        label: 'Medication',
                        onPressed: () {
                          Navigator.pushNamed(context, '/medication_screen');
                        },
                      ),
                      _buildDashboardButton(
                        color: Colors.blue.shade100,
                        icon: Icons.water_drop,
                        label: 'Hydration',
                        onPressed: () {
                          // Handle Hydration action
                        },
                      ),
                      _buildDashboardButton(
                        color: Colors.green.shade100,
                        icon: Icons.restaurant,
                        label: 'Nutrition',
                        onPressed: () {
                          Navigator.pushNamed(context, '/nutrition'); // Navigate to Nutrition page
                        },
                      ),
                      _buildDashboardButton(
                        color: Colors.red.shade200,
                        icon: Icons.format_list_bulleted, // Updated icon for Tasks
                        label: 'Tasks',
                        onPressed: () {
                          Navigator.pushNamed(context, '/tasks'); // Navigate to Tasks page
                        },
                      ),
                      _buildDashboardButton(
                        color: Colors.grey.shade300,
                        icon: Icons.help,
                        label: 'Help',
                        onPressed: () {
                          // Handle Help action
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardButton({
    required Color color,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        padding: const EdgeInsets.all(12.0), // Adjust padding for horizontal layout
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: Colors.black), // Icon on the left
          const SizedBox(width: 8), // Spacing between icon and text
          Text(
            label,
            style: const TextStyle(
              fontSize: 14, // Adjust font size
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
