import 'package:flutter/material.dart';

class HydrationScreen extends StatelessWidget {
  const HydrationScreen({super.key});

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
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              "Hydration",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildHydrationBox(
                  context,
                  period: 'Morning',
                  time: '08:00 - 12:00',
                  amount: '750 ml',
                  isConfirmed: true,
                ),
                _buildHydrationBox(
                  context,
                  period: 'Afternoon',
                  time: '12:00 - 18:00',
                  amount: '1000 ml',
                  isConfirmed: false,
                ),
                _buildHydrationBox(
                  context,
                  period: 'Evening',
                  time: '18:00 - 22:00',
                  amount: '250 ml',
                  isConfirmed: false,
                ),
              ],
            ),
          ),
        ],
      ),
    ),


    );
  }

  Widget _buildHydrationBox(BuildContext context,
    {required String period,
    required String time,
    required String amount,
    required bool isConfirmed}) {
  return Container(
    width: MediaQuery.of(context).size.width * 0.28,
    height: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.blue.shade50,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.blue.shade200),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.local_drink, size: 48, color: Colors.blue.shade700),
        const SizedBox(height: 16),
        Text(
          period,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        Text(time, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        const SizedBox(height: 12),
        Text(amount, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 20),
        isConfirmed
            ? const Icon(Icons.check_circle, color: Colors.green, size: 28)
            : ElevatedButton(
                onPressed: () {
                  // Lógica de confirmação
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  backgroundColor: Colors.blue,
                ),
                child: const Text('Confirm', style: TextStyle(fontSize: 14)),
              ),
      ],
    ),
  );
}

}
