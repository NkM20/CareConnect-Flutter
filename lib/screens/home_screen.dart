import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFD9D9D9),
        title: RichText(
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
        centerTitle: true,
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/login'); // Ensure this navigates to the login page
            },
            icon: const Icon(Icons.login, color: Colors.blue),
            label: const Text(
              'Login',
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFAFEFF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 800;

          return Column(
            children: [
              Expanded(
                child: isWide
                    ? Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'Welcome to CareConnect',
                                    style: TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'CareConnect is your innovative solution for efficient home care management. '
                                    'Track health metrics, set reminders, and ensure the safety of your loved ones.',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                  const Text(
                                    'Why Choose Us?',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Column(
                                    children: const [
                                      _FeatureRow(
                                        icon: Icons.check_circle,
                                        text: 'Medication reminders and health tracking.',
                                      ),
                                      SizedBox(height: 8),
                                      _FeatureRow(
                                        icon: Icons.check_circle,
                                        text: 'Secure communication and emergency alerts.',
                                      ),
                                      SizedBox(height: 8),
                                      _FeatureRow(
                                        icon: Icons.check_circle,
                                        text: 'Family-based access control and reports.',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 32),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pushNamed(context, '/login');
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 12,
                                      ),
                                    ),
                                    child: const Text(
                                      'Get Started',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Image.asset(
                              'assets/images/home-image.png',
                              fit: BoxFit.cover,
                              height: double.infinity,
                            ),
                          ),
                        ],
                      )
                    : GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        padding: const EdgeInsets.all(16.0),
                        children: [
                          Image.asset(
                            'assets/images/home-image.png',
                            fit: BoxFit.cover,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Welcome to CareConnect',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'CareConnect is your innovative solution for efficient home care management. '
                                'Track health metrics, set reminders, and ensure the safety of your loved ones.',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'Why Choose Us?',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const _FeatureRow(
                                icon: Icons.check_circle,
                                text: 'Medication reminders and health tracking.',
                              ),
                              const SizedBox(height: 8),
                              const _FeatureRow(
                                icon: Icons.check_circle,
                                text: 'Secure communication and emergency alerts.',
                              ),
                              const SizedBox(height: 8),
                              const _FeatureRow(
                                icon: Icons.check_circle,
                                text: 'Family-based access control and reports.',
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/login');
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                ),
                                child: const Text(
                                  'Get Started',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
              Container(
                color: const Color(0xFFD9D9D9),
                padding: const EdgeInsets.all(16.0),
                child: const Center(
                  child: Text(
                    '© 2025 CareConnect. All rights reserved.',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.green),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }
}
