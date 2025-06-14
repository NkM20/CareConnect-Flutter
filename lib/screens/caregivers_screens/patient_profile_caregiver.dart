import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class PatientProfileCaregiver extends StatefulWidget {
  const PatientProfileCaregiver({super.key});

  @override
  State<PatientProfileCaregiver> createState() =>
      _PatientProfileCaregiverState();
}

class _PatientProfileCaregiverState extends State<PatientProfileCaregiver> {
  late Map<String, dynamic> patient;
  List<Map<String, dynamic>> tasks = [];
  List<Map<String, dynamic>> alerts = [];
  List<Map<String, dynamic>> medications = [];
  String filterText = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is Map<String, dynamic>) {
      patient = args;
      fetchTasks();
      fetchAlerts();
      fetchMedications();
    }
  }

  Future<void> fetchTasks() async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('tasks')
            .where('patient_id', isEqualTo: patient['id'])
            .get();

    setState(() {
      tasks = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Future<void> fetchMedications() async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('medications')
            .where('patient_id', isEqualTo: patient['id'])
            .get();

    setState(() {
      medications = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Future<void> fetchAlerts() async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('alerts')
            .where('patient_id', isEqualTo: patient['id'])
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
    final caregiverId = patient['caregiver_id'];
    final patientId = patient['id'];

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

  void addTask() async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController timeController = TextEditingController();
    TimeOfDay? selectedTime;

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Add Task'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Task Name'),
                ),
                TextField(
                  controller: timeController,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Time'),
                  onTap: () async {
                    final TimeOfDay? pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (pickedTime != null) {
                      selectedTime = pickedTime;
                      timeController.text = pickedTime.format(context);
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isEmpty || selectedTime == null)
                    return;
                  final newTask = {
                    'id': const Uuid().v4(),
                    'patient_id': patient['id'],
                    'name': nameController.text,
                    'time': selectedTime!.format(context),
                  };
                  await FirebaseFirestore.instance
                      .collection('tasks')
                      .add(newTask);
                  fetchTasks();
                  Navigator.pop(context);
                },
                child: const Text('Add'),
              ),
            ],
          ),
    );
  }

  void addMedication() async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController dosageController = TextEditingController();
    final TextEditingController timeController = TextEditingController();
    TimeOfDay? selectedTime;

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Add Medication'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextField(
                  controller: dosageController,
                  decoration: const InputDecoration(labelText: 'Dosage'),
                ),
                TextField(
                  controller: timeController,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Time'),
                  onTap: () async {
                    final TimeOfDay? pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (pickedTime != null) {
                      selectedTime = pickedTime;
                      timeController.text = pickedTime.format(context);
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isEmpty ||
                      dosageController.text.isEmpty ||
                      selectedTime == null)
                    return;
                  final newMed = {
                    'id': const Uuid().v4(),
                    'patient_id': patient['id'],
                    'name': nameController.text,
                    'dosage': dosageController.text,
                    'time': selectedTime!.format(context),
                    'taken': false,
                  };
                  await FirebaseFirestore.instance
                      .collection('medications')
                      .add(newMed);
                  fetchMedications();
                  Navigator.pop(context);
                },
                child: const Text('Add'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (patient.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('No patient data provided.')),
      );
    }

    final String name = patient['name'] ?? 'Unnamed';
    final String email = patient['email'] ?? 'No email';
    final String image =
        patient['image'] ?? 'assets/images/default-profile-picture.png';
    final int age = calculateAge(patient['dob'] ?? '');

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
                  onPressed:
                      () =>
                          Navigator.pushNamed(context, '/caregiver_dashboard'),
                  child: const Text(
                    'Dashboard',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/patients'),
                  child: const Text(
                    'Patients',
                    style: TextStyle(color: Colors.blue),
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
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Search tasks or alerts...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => filterText = value),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(backgroundImage: AssetImage(image), radius: 40),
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
              Row(
                children: [
                  ElevatedButton(
                    onPressed: addTask,
                    child: const Text('Add Task'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: addMedication,
                    child: const Text('Add Medication'),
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
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {},
                child: const Text('Download Report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
