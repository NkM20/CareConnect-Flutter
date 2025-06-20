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

    final Set<String> seenPatientIds = {};
    final List<Map<String, dynamic>> patients = [];

    for (var doc in links.docs) {
      final patientId = doc['patient_id'];
      if (seenPatientIds.contains(patientId)) continue; // Prevent duplicates
      seenPatientIds.add(patientId);

      final patientRef =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(patientId)
              .get();
      if (patientRef.exists) {
        final data = patientRef.data()!..['id'] = patientRef.id;
        patients.add({
          'id': patientRef.id,
          'name': data['name'],
          'email': data['email'],
          'image':
              (data['profileImage'] != null &&
                      data['profileImage'].toString().startsWith('http'))
                  ? data['profileImage']
                  : 'assets/images/default-profile-picture.png',
          'dob': data['dob'] ?? '',
        });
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

  int _calculateAge(String dob) {
    try {
      final parts = dob.split('/');
      final birthDate = DateTime(
        int.parse(parts[2]),
        int.parse(parts[1]),
        int.parse(parts[0]),
      );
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
                  onPressed:
                      () =>
                          Navigator.pushNamed(context, '/caregiver_dashboard'),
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
                  onPressed: () => Navigator.pushNamed(context, '/patients'),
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
          StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection('notifications')
                    .where(
                      'caregiver_id',
                      isEqualTo: FirebaseAuth.instance.currentUser!.uid,
                    )
                    .snapshots(),
            builder: (context, snapshot) {
              final docs = snapshot.data?.docs ?? [];

              return Stack(
                children: [
                  PopupMenuButton(
                    icon: const Icon(Icons.notifications, color: Colors.black),
                    onOpened: () async {
                      // Marcar todas como lidas ao abrir
                      for (var doc in docs) {
                        await doc.reference.update({'read': true});
                      }
                    },
                    itemBuilder: (context) {
                      if (docs.isEmpty) {
                        return [
                          const PopupMenuItem(child: Text("No notifications")),
                        ];
                      }

                      return docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>? ?? {};
                        final message = data['message'] ?? 'No message';
                        final timestamp = data['timestamp'];
                        final docRef = doc.reference;

                        String timeString = '';
                        if (timestamp is Timestamp) {
                          final time = timestamp.toDate();
                          timeString =
                              '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
                        }

                        return PopupMenuItem(
                          child: ListTile(
                            leading: const Icon(
                              Icons.notifications,
                              color: Colors.blue,
                            ),
                            title: Text(
                              message,
                              style: const TextStyle(fontSize: 14),
                            ),
                            subtitle: Text(
                              timeString,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete,
                                size: 20,
                                color: Colors.grey,
                              ),
                              onPressed: () async {
                                await docRef.delete();
                                Navigator.pop(context); // Fecha o dropdown
                              },
                            ),
                          ),
                        );
                      }).toList();
                    },
                  ),
                  if (docs.where((d) => !(d['read'] ?? false)).isNotEmpty)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${docs.where((d) => !(d['read'] ?? false)).length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.black),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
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
                        onPressed: () async {
                          await showDialog(
                            context: context,
                            builder: (context) {
                              final TextEditingController
                              _dialogEmailController = TextEditingController();
                              String? errorText;
                              bool isLoading = false;
                              return StatefulBuilder(
                                builder: (context, setState) {
                                  return Dialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    backgroundColor: const Color(0xFFF6F1FA),
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        maxWidth: 400,
                                      ),
                                      padding: const EdgeInsets.all(28),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const CircleAvatar(
                                            radius: 32,
                                            backgroundColor: Color(0xFF4CAF50),
                                            child: Icon(
                                              Icons.person_add,
                                              color: Colors.white,
                                              size: 38,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          const Text(
                                            'Add Patient',
                                            style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          const Text(
                                            'Enter the email of the older adult you want to add\nto your care list.',
                                            style: TextStyle(
                                              fontSize: 15,
                                              color: Colors.black54,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 24),
                                          TextField(
                                            controller: _dialogEmailController,
                                            decoration: InputDecoration(
                                              labelText: 'Older Adult Email',
                                              prefixIcon: const Icon(
                                                Icons.email_outlined,
                                              ),
                                              border:
                                                  const OutlineInputBorder(),
                                              errorText: errorText,
                                            ),
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            onChanged: (_) {
                                              if (errorText != null)
                                                setState(
                                                  () => errorText = null,
                                                );
                                            },
                                          ),
                                          const SizedBox(height: 24),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              ElevatedButton.icon(
                                                onPressed:
                                                    () =>
                                                        Navigator.of(
                                                          context,
                                                        ).pop(),
                                                icon: const Icon(
                                                  Icons.cancel,
                                                  color: Colors.black,
                                                ),
                                                label: const Text(
                                                  'Cancel',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.white,
                                                  elevation: 0,
                                                  side: BorderSide.none,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 24,
                                                        vertical: 12,
                                                      ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              ElevatedButton.icon(
                                                onPressed:
                                                    isLoading
                                                        ? null
                                                        : () async {
                                                          final email =
                                                              _dialogEmailController
                                                                  .text
                                                                  .trim();
                                                          if (email.isEmpty) {
                                                            setState(
                                                              () =>
                                                                  errorText =
                                                                      'Please enter an email.',
                                                            );
                                                            return;
                                                          }
                                                          if (!RegExp(
                                                            r"^[\w\.-]+@[\w\.-]+\.\w+",
                                                          ).hasMatch(email)) {
                                                            setState(
                                                              () =>
                                                                  errorText =
                                                                      'Enter a valid email.',
                                                            );
                                                            return;
                                                          }
                                                          setState(
                                                            () =>
                                                                isLoading =
                                                                    true,
                                                          );

                                                          // Busca o user com o email e role correto
                                                          final userResult =
                                                              await FirebaseFirestore
                                                                  .instance
                                                                  .collection(
                                                                    'users',
                                                                  )
                                                                  .where(
                                                                    'email',
                                                                    isEqualTo:
                                                                        email,
                                                                  )
                                                                  .where(
                                                                    'role',
                                                                    isEqualTo:
                                                                        'older_adult',
                                                                  )
                                                                  .limit(1)
                                                                  .get();

                                                          if (userResult
                                                              .docs
                                                              .isEmpty) {
                                                            setState(() {
                                                              isLoading = false;
                                                              errorText =
                                                                  'Older adult not found.';
                                                            });
                                                            return;
                                                          }

                                                          final patientId =
                                                              userResult
                                                                  .docs
                                                                  .first
                                                                  .id;
                                                          final caregiverId =
                                                              FirebaseAuth
                                                                  .instance
                                                                  .currentUser!
                                                                  .uid;

                                                          // Verifica se já existe relação
                                                          final existing =
                                                              await FirebaseFirestore
                                                                  .instance
                                                                  .collection(
                                                                    'caregiver_patients',
                                                                  )
                                                                  .where(
                                                                    'caregiver_id',
                                                                    isEqualTo:
                                                                        caregiverId,
                                                                  )
                                                                  .where(
                                                                    'patient_id',
                                                                    isEqualTo:
                                                                        patientId,
                                                                  )
                                                                  .limit(1)
                                                                  .get();

                                                          if (existing
                                                              .docs
                                                              .isNotEmpty) {
                                                            setState(() {
                                                              isLoading = false;
                                                              errorText =
                                                                  'This older adult is already linked to you.';
                                                            });
                                                            return;
                                                          }

                                                          await linkPatientToCaregiver(
                                                            email,
                                                          );
                                                          setState(
                                                            () =>
                                                                isLoading =
                                                                    false,
                                                          );
                                                          Navigator.of(
                                                            context,
                                                          ).pop();
                                                        },
                                                icon:
                                                    isLoading
                                                        ? const SizedBox(
                                                          width: 18,
                                                          height: 18,
                                                          child:
                                                              CircularProgressIndicator(
                                                                strokeWidth: 2,
                                                                color:
                                                                    Colors
                                                                        .white,
                                                              ),
                                                        )
                                                        : const Icon(
                                                          Icons.check,
                                                          color: Colors.white,
                                                        ),
                                                label: const Text(
                                                  'Link Patient',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: const Color(
                                                    0xFF4CAF50,
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 24,
                                                        vertical: 12,
                                                      ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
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
                            builder:
                                (_) => AlertDialog(
                                  title: const Text('Add Task'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      DropdownButtonFormField<String>(
                                        hint: const Text('Select Patient'),
                                        value: _selectedPatientId,
                                        items:
                                            _linkedPatients
                                                .map(
                                                  (p) =>
                                                      DropdownMenuItem<String>(
                                                        value:
                                                            p['id'] as String,
                                                        child: Text(p['name']),
                                                      ),
                                                )
                                                .toList(),
                                        onChanged:
                                            (v) => setState(
                                              () => _selectedPatientId = v,
                                            ),
                                      ),
                                      TextField(
                                        controller: _taskNameController,
                                        decoration: const InputDecoration(
                                          labelText: 'Task Name',
                                        ),
                                      ),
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
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        addTaskForPatient();
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Add'),
                                    ),
                                  ],
                                ),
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children:
                            _linkedPatients.map((p) {
                              final age = _calculateAge(p['dob']);
                              return Container(
                                width: 130,
                                margin: const EdgeInsets.only(right: 12),
                                child: Card(
                                  elevation: 3,
                                  child: Column(
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(4),
                                            ),
                                        child:
                                            p['image'].toString().startsWith(
                                                  'http',
                                                )
                                                ? Image.network(
                                                  p['image'],
                                                  height: 100,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) => const Icon(
                                                        Icons.error,
                                                      ),
                                                )
                                                : Image.asset(
                                                  p['image'],
                                                  height: 100,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          children: [
                                            Text(
                                              p['name'],
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              'Age: $age',
                                              style: const TextStyle(
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Recent Alerts',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ..._alerts.map(
                          (alert) => Row(
                            children: [
                              const Icon(
                                Icons.circle,
                                size: 8,
                                color: Colors.black,
                              ),
                              const SizedBox(width: 6),
                              Expanded(child: Text(alert)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                "Today's Tasks",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DataTable(
                columns: const [
                  DataColumn(label: Text('Task')),
                  DataColumn(label: Text('Patient')),
                  DataColumn(label: Text('Time')),
                  DataColumn(label: Text('Status')),
                ],
                rows:
                    _todayTasks.map((t) {
                      return DataRow(
                        cells: [
                          DataCell(Text(t['name'] ?? '')),
                          DataCell(Text(t['patient_name'] ?? '')),
                          DataCell(Text(t['time'] ?? '')),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    t['status'] == 'missed'
                                        ? Colors.red[100]
                                        : Colors.green[100],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                t['status'].toString(),
                                style: TextStyle(
                                  color:
                                      t['status'] == 'missed'
                                          ? Colors.red
                                          : Colors.green,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Summary',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('Check-ins Today\n4 / 5'),
                        SizedBox(height: 12),
                        Text('Medications\n12 / 15'),
                        SizedBox(height: 12),
                        Text('SOS\n0'),
                      ],
                    ),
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
