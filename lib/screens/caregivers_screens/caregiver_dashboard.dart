import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class CaregiverDashboard extends StatefulWidget {
  const CaregiverDashboard({super.key});

  @override
  State<CaregiverDashboard> createState() => _CaregiverDashboardState();
}

class _CaregiverDashboardState extends State<CaregiverDashboard> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _taskNameController = TextEditingController();
  final TextEditingController _taskDescriptionController =
      TextEditingController();
  final List<Map<String, dynamic>> _linkedPatients = [];
  final List<Map<String, dynamic>> _todayTasks = [];
  final List<String> _alerts = [];
  String caregiverName = '';
  String? _selectedPatientId;

  Future<void> linkPatientToCaregiver(String email) async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('users')
              .where('email', isEqualTo: email)
              .where('role', isEqualTo: 'older_adult')
              .get();

      if (querySnapshot.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No older adult found with this email')),
        );
        return;
      }

      final patientId = querySnapshot.docs.first.id;
      final currentUser = FirebaseAuth.instance.currentUser;

      await FirebaseFirestore.instance.collection('caregiver_patients').add({
        'caregiver_id': currentUser!.uid,
        'patient_id': patientId,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Patient linked successfully')),
      );

      fetchLinkedPatients();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> fetchLinkedPatients() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    final caregiverId = currentUser!.uid;

    final caregiverSnapshot =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(caregiverId)
            .get();

    if (caregiverSnapshot.exists) {
      setState(() {
        caregiverName = caregiverSnapshot.data()!['name'] ?? '';
      });
    }

    final links =
        await FirebaseFirestore.instance
            .collection('caregiver_patients')
            .where('caregiver_id', isEqualTo: caregiverId)
            .get();

    final List<Map<String, dynamic>> patients = [];

    for (var doc in links.docs) {
      final patientRef =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(doc['patient_id'])
              .get();
      if (patientRef.exists) {
        final data = patientRef.data()!..['id'] = patientRef.id;
        patients.add(data);
        await fetchTasksForPatient(data);
      }
    }

    setState(() {
      _linkedPatients.clear();
      _linkedPatients.addAll(patients);
    });
  }

  Future<void> fetchTasksForPatient(Map<String, dynamic> patient) async {
    final today = DateTime.now();
    final dateStr =
        "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

    final taskSnapshot =
        await FirebaseFirestore.instance
            .collection('tasks')
            .where('patient_id', isEqualTo: patient['id'])
            .where('date', isEqualTo: dateStr)
            .get();

    for (var doc in taskSnapshot.docs) {
      final data = doc.data();
      data['patient_name'] = patient['name'];
      _todayTasks.add(data);

      if (data['status'] == 'missed') {
        _alerts.add(
          "${patient['name']} missed ${data['name']} at ${data['time']}",
        );
      }
    }

    setState(() {});
  }

  Future<void> addTaskForPatient() async {
    if (_selectedPatientId == null || _taskNameController.text.isEmpty) return;

    final now = DateTime.now();
    final dateStr = DateFormat('yyyy-MM-dd').format(now);
    final timeStr = DateFormat('HH:mm').format(now);

    await FirebaseFirestore.instance.collection('tasks').add({
      'patient_id': _selectedPatientId,
      'name': _taskNameController.text,
      'description': _taskDescriptionController.text,
      'date': dateStr,
      'time': timeStr,
      'status': 'pending',
    });

    _taskNameController.clear();
    _taskDescriptionController.clear();
    _selectedPatientId = null;
    fetchLinkedPatients();
  }

  String getGreeting() {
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
  void initState() {
    super.initState();
    fetchLinkedPatients();
  }

  @override
  Widget build(BuildContext context) {
    final todayFormatted = DateFormat('EEEE, MMMM d').format(DateTime.now());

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
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/caregiver_dashboard');
                  },
                  child: Text(
                    'Dashboard',
                    style: TextStyle(
                      color:
                          ModalRoute.of(context)?.settings.name ==
                                  '/caregiver_dashboard'
                              ? Colors.blue
                              : Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/patients');
                  },
                  child: Text(
                    'Patients',
                    style: TextStyle(
                      color:
                          ModalRoute.of(context)?.settings.name == '/patients'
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
            onPressed: () {},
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
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${getGreeting()}, $caregiverName!',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        todayFormatted,
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Add Patient'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('Email of older adult'),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _emailController,
                                      decoration: InputDecoration(
                                        hintText: 'Enter email',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8.0,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed:
                                        () => Navigator.of(context).pop(),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.grey[600],
                                    ),
                                    child: const Text(
                                      'Cancel',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      linkPatientToCaregiver(
                                        _emailController.text,
                                      );
                                      Navigator.of(context).pop();
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    child: const Text(
                                      'Link Patient',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        icon: const Icon(Icons.person_add, color: Colors.white),
                        label: const Text(
                          'Add Patient',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Add Task'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    DropdownButtonFormField<String>(
                                      hint: const Text('Select Patient'),
                                      value: _selectedPatientId,
                                      items:
                                          _linkedPatients.map((patient) {
                                            return DropdownMenuItem<String>(
                                              value: patient['id'],
                                              child: Text(
                                                patient['name'] ?? 'Unnamed',
                                              ),
                                            );
                                          }).toList(),
                                      onChanged: (value) {
                                        setState(
                                          () => _selectedPatientId = value,
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _taskNameController,
                                      decoration: const InputDecoration(
                                        labelText: 'Task Name',
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _taskDescriptionController,
                                      decoration: const InputDecoration(
                                        labelText: 'Description',
                                      ),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed:
                                        () => Navigator.of(context).pop(),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      addTaskForPatient();
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text('Add Task'),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text(
                          'Add Task',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Linked Patients:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._linkedPatients.map(
                (p) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(p['name'] ?? 'Unnamed'),
                    subtitle: Text(p['email'] ?? 'No email'),
                    onTap:
                        () => Navigator.pushNamed(
                          context,
                          '/patient_profile',
                          arguments: p,
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Today's Tasks:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._todayTasks.map(
                (t) => ListTile(
                  title: Text(t['name'] ?? 'Task'),
                  subtitle: Text('${t['patient_name']} at ${t['time']}'),
                  trailing: Text(
                    t['status'],
                    style: TextStyle(
                      color:
                          t['status'] == 'missed' ? Colors.red : Colors.green,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Alerts:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._alerts.map(
                (a) => ListTile(
                  leading: const Icon(Icons.warning, color: Colors.red),
                  title: Text(a),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
