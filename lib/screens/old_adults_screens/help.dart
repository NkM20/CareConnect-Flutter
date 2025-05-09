import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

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
              child: const Text(
                'Dashboard',
                style: TextStyle(color: Colors.blue),
              ),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/manage_caregivers');
              },
              child: const Text(
                'Caregivers',
                style: TextStyle(color: Colors.black),
              ),
            ),
            const Spacer(),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.black),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Centraliza verticalmente o título usando Expanded
            Expanded(
              flex: 1,
              child: Center(
                child: Text(
                  'Help',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            // Bloco dos itens
            Expanded(
              flex: 4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      HelpItem(
                        icon: Icons.check_circle,
                        color: Colors.green,
                        title: 'Check-In',
                        description:
                            'Tap ‘Check-in’ to confirm you are doing well.',
                      ),
                      HelpItem(
                        icon: Icons.medication,
                        color: Colors.blue,
                        title: 'Medication',
                        description:
                            'Tap ‘Medication’ to see your medications and mark them as taken.',
                      ),
                    ],
                  ),
                  const SizedBox(height: 72),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      HelpItem(
                        icon: Icons.local_drink,
                        color: Colors.indigo,
                        title: 'Hydration',
                        description:
                            'Tap ‘Hydration to confirm you’ve hydrated your self.',
                      ),
                      HelpItem(
                        icon: Icons.restaurant,
                        color: Colors.green,
                        title: 'Check-In',
                        description:
                            'Tap ‘Nutrition’ to confirm you’ve eaten your meals.',
                      ),
                    ],
                  ),
                  const SizedBox(height: 72),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      HelpItem(
                        icon: Icons.list_alt,
                        color: Color(0xFFDC4F4F),
                        title: 'Tasks',
                        description:
                            'Tap ‘Tasks’ to see and check off your tasks for the day.',
                      ),
                      HelpItem(
                        icon: Icons.warning,
                        color: Colors.red,
                        title: 'Emergency',
                        description:
                            'In case of emergency, tap the ‘Emergency’ button to get help.',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HelpItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const HelpItem({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.42,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                      const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
