import 'package:flutter/material.dart';

class OldAdultDashboard extends StatelessWidget {
  const OldAdultDashboard({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 18) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final String userName = "John"; // Replace with dynamic user data

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          // Greeting Section
          Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              image: const DecorationImage(
                image: AssetImage('assets/images/dashboard-bg.jpg'),
                fit: BoxFit.cover,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5), // Add a semi-transparent overlay
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${_getGreeting()}, $userName!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Dashboard Buttons
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _DashboardButton(
                    icon: Icons.medication,
                    label: 'Medication',
                    onTap: () {
                      // Navigate to Medication Reminders
                    },
                  ),
                  _DashboardButton(
                    icon: Icons.check_circle,
                    label: 'Check-In',
                    onTap: () {
                      // Navigate to Check-In Reminders
                    },
                  ),
                  _DashboardButton(
                    icon: Icons.water_drop,
                    label: 'Hydration',
                    onTap: () {
                      // Navigate to Hydration Reminders
                    },
                  ),
                  _DashboardButton(
                    icon: Icons.health_and_safety,
                    label: 'Health Logs',
                    onTap: () {
                      // Navigate to Health Tracking
                    },
                  ),
                  _DashboardButton(
                    icon: Icons.calendar_today,
                    label: 'Calendar',
                    onTap: () {
                      // Navigate to Calendar
                    },
                  ),
                  _DashboardButton(
                    icon: Icons.group_add,
                    label: 'Manage Caregivers',
                    onTap: () {
                      // Navigate to Add Caregivers
                    },
                  ),
                  _DashboardButton(
                    icon: Icons.chat,
                    label: 'Messages',
                    onTap: () {
                      // Navigate to Communication System
                    },
                  ),
                  _DashboardButton(
                    icon: Icons.report,
                    label: 'Reports',
                    onTap: () {
                      // Navigate to Reports & Monitoring
                    },
                  ),
                  _SOSButton(
                    icon: Icons.warning,
                    label: 'SOS',
                    onTap: () {
                      // Trigger SOS functionality
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DashboardButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green.shade100,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: Colors.green),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SOSButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SOSButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: Colors.white),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
