import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import the intl package for time formatting

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  bool _morningCheckInEnabled = false;
  bool _eveningCheckInEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkTimeEligibility();
  }

  void _checkTimeEligibility() {
    final now = DateTime.now();
    final hour = now.hour;

    // Check for morning eligibility (10 AM to 12 PM)
    if (hour >= 10 && hour < 12) {
      _morningCheckInEnabled = true;
    } else {
      _morningCheckInEnabled = false;
    }

    // Check for evening eligibility (6 PM to 8 PM - Example times)
    if (hour >= 18 && hour < 20) {
      _eveningCheckInEnabled = true;
    } else {
      _eveningCheckInEnabled = false;
    }

    // You might want to refresh this periodically if the user stays on the page for a long time
    // For a simple example, we'll just check once on initialization.
  }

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
              child: const Text('Dashboard', style: TextStyle(color: Colors.blue)),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/manage_caregivers');
              },
              child: const Text('Caregivers', style: TextStyle(color: Colors.black)),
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
            icon: const Icon(Icons.warning, color: Colors.red),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Column(
                      children: [
                        Icon(Icons.warning, size: 48, color: Colors.red),
                        const SizedBox(height: 8),
                        const Text(
                          'Activate Emergency',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    content: const Text(
                      'Are you sure you want to activate the emergency button?',
                      textAlign: TextAlign.center,
                    ),
                    actionsAlignment: MainAxisAlignment.spaceEvenly,
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(); // Close the dialog
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.grey.shade300,
                        ),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop(); // Close the dialog
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Emergency activated! Help is on the way.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Activate'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.black),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () {
              Navigator.pushNamed(context, '/home_screen');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Check-In',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Confirm your well-being twice a day.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCheckInCard(
                  context: context,
                  timeOfDay: 'Morning',
                  time: 'By 10:00 am',
                  icon: Icons.wb_sunny,
                  iconColor: Colors.amber,
                  buttonEnabled: _morningCheckInEnabled,
                  isCheckedIn:
                      false, // You'll need to manage the checked-in state
                ),
                _buildCheckInCard(
                  context: context,
                  timeOfDay: 'Evening',
                  time: 'By 6:00 pm', // Adjusted evening time
                  icon: Icons.nightlight_round,
                  iconColor: Colors.indigo,
                  buttonEnabled: _eveningCheckInEnabled,
                  isCheckedIn:
                      false, // You'll need to manage the checked-in state
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckInCard({
    required BuildContext context,
    required String timeOfDay,
    required String time,
    required IconData icon,
    required Color iconColor,
    required bool buttonEnabled,
    required bool isCheckedIn,
  }) {
    final cardWidth =
        MediaQuery.of(context).size.width * 0.45; // Make cards wider
    return Container(
      width: cardWidth,
      padding: const EdgeInsets.all(24.0), // Increase padding for bigger card
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12), // More rounded corners
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 70, // Bigger icon
            color: iconColor,
          ),
          const SizedBox(height: 20),
          Text(
            timeOfDay,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ), // Bigger text
          ),
          Text(
            time,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ), // Bigger text
          ),
          const SizedBox(height: 20),
          if (buttonEnabled && !isCheckedIn)
            ElevatedButton(
              onPressed: () {
                // Handle check-in logic and update the isCheckedIn state
                setState(() {
                  if (timeOfDay == 'Morning') {
                    // Mark morning as checked in
                  } else {
                    // Mark evening as checked in
                  }
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$timeOfDay Check-In Confirmed')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2F8369),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 16,
                ), // Bigger button
              ),
              child: const Text(
                'Check-In',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                ), // Bigger text
              ),
            )
          else
            Icon(
              Icons.check_circle,
              color: const Color(0xFF2F8369),
              size: 50, // Bigger checkmark
            ),
        ],
      ),
    );
  }
}
