import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

class PatientProfileCaregiver extends StatefulWidget {
  const PatientProfileCaregiver({super.key});

  @override
  State<PatientProfileCaregiver> createState() =>
      _PatientProfileCaregiverState();
}

class _PatientProfileCaregiverState extends State<PatientProfileCaregiver> {
  Map<String, dynamic>? patient;
  List<Map<String, dynamic>> tasks = [];
  List<Map<String, dynamic>> alerts = [];
  List<Map<String, dynamic>> medications = [];
  String filterText = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is Map<String, dynamic>) {
      patient = Map<String, dynamic>.from(args);
      fetchTasks();
      fetchAlerts();
      fetchMedications();
    }
  }

  Future<void> fetchPatient(String patientId) async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(patientId)
            .get();
    if (snapshot.exists) {
      setState(() {
        patient = snapshot.data()!..['id'] = snapshot.id;
      });
      fetchTasks();
      fetchAlerts();
      fetchMedications();
    }
  }

  Future<void> fetchTasks() async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('tasks')
            .where('patient_id', isEqualTo: patient!['id'])
            .get();
    setState(() {
      tasks = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Future<void> fetchMedications() async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('medications')
            .where('patient_id', isEqualTo: patient!['id'])
            .get();
    setState(() {
      medications = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Future<void> fetchAlerts() async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('alerts')
            .where('patient_id', isEqualTo: patient!['id'])
            .get();
    setState(() {
      alerts = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  int calculateAge(String dob) {
    try {
      final birthDate = DateFormat('dd/MM/yyyy').parse(dob);
      final today = DateTime.now();
      int age = today.year - birthDate.year;
      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }
      return age;
    } catch (_) {
      return 0;
    }
  }

  Future<void> unlinkPatient() async {
    final caregiverId = FirebaseAuth.instance.currentUser?.uid;
    final patientId = patient!['id'];

    final query =
        await FirebaseFirestore.instance
            .collection('caregiver_patients')
            .where('caregiver_id', isEqualTo: caregiverId)
            .where('patient_id', isEqualTo: patientId)
            .get();

    for (var doc in query.docs) {
      await doc.reference.delete();
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (patient == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final String name = patient!['name'] ?? 'Unnamed';
    final String email = patient!['email'] ?? 'No email';
    final String imageUrl =
        (patient!['profileImage'] ?? patient!['image'] ?? '').toString();
    final int age = calculateAge(patient!['dob'] ?? '');

    final filteredTasks =
        tasks
            .where(
              (task) => task['name'].toString().toLowerCase().contains(
                filterText.toLowerCase(),
              ),
            )
            .toList();
    final filteredAlerts =
        alerts
            .where(
              (alert) => alert['message'].toString().toLowerCase().contains(
                filterText.toLowerCase(),
              ),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Profile'),
        backgroundColor: const Color(0xFFD9D9D9),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () => Navigator.pushNamed(context, '/home_screen'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage:
                        imageUrl.startsWith('http')
                            ? NetworkImage(imageUrl)
                            : const AssetImage(
                                  'assets/images/default-profile-picture.png',
                                )
                                as ImageProvider,
                    backgroundColor: Colors.grey[200],
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('$age years old'),
                      Text(email),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: unlinkPatient,
                    icon: const Icon(Icons.link_off),
                    label: const Text('Unlink Patient'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  title: const Text('Assigned Tasks'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:
                        filteredTasks
                            .map(
                              (task) =>
                                  Text('- ${task['name']} at ${task['time']}'),
                            )
                            .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  title: const Text('Medications'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:
                        medications
                            .map(
                              (med) => Text(
                                '- ${med['name']} ${med['dosage']} at ${med['time']} (${med['taken'] ? "Taken" : "Not Taken"})',
                              ),
                            )
                            .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  title: const Text('Alert History'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:
                        filteredAlerts
                            .map(
                              (alert) => Text(
                                '- ${alert['message']} at ${alert['date']}',
                              ),
                            )
                            .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
