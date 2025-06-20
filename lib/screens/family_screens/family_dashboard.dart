import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FamilyDashboard extends StatefulWidget {
  const FamilyDashboard({super.key});

  @override
  State<FamilyDashboard> createState() => _FamilyDashboardState();
}

class _FamilyDashboardState extends State<FamilyDashboard> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<Map<String, dynamic>> patients = [];
  List<Map<String, dynamic>> alerts = [];
  List<Map<String, dynamic>> tasks = [];
  List<Map<String, dynamic>> dailyEvents = [];
  bool loading = true;
  String familyName = '';

  @override
  void initState() {
    super.initState();
    fetchFamilyName();
    fetchAll();
  }

  Future<void> fetchFamilyName() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;
    final userDoc =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();
    if (userDoc.exists) {
      setState(() {
        familyName = userDoc.data()?['name'] ?? '';
      });
    }
  }

  Future<void> fetchAll() async {
    try {
      await fetchPatients();
      await fetchAlerts();
      await fetchTasks();
      await fetchDailyEvents();
    } catch (e, st) {
      print('Error in fetchAll: $e\n$st');
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> fetchPatients() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final relationSnapshot =
        await FirebaseFirestore.instance
            .collection('family_patients')
            .where('family_id', isEqualTo: currentUser.uid)
            .get();

    final patientIds =
        relationSnapshot.docs.map((doc) => doc['patient_id']).toList();

    if (patientIds.isEmpty) {
      setState(() {
        patients = [];
      });
      return;
    }

    final userSnapshot =
        await FirebaseFirestore.instance
            .collection('users')
            .where(FieldPath.documentId, whereIn: patientIds)
            .get();

    setState(() {
      patients =
          userSnapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'name': data['name'] ?? 'Unknown',
              'age': _calculateAge(data['dob']),
              'image': (data['profileImage'] ?? data['image'] ?? '').toString(),
              'uid': doc.id,
            };
          }).toList();
    });
  }

  Future<void> fetchAlerts() async {
    if (patients.isEmpty) {
      setState(() => alerts = []);
      return;
    }
    final ids = patients.map((p) => p['uid']).toList();
    final snapshot =
        await FirebaseFirestore.instance
            .collection('alerts')
            .where('patient_id', whereIn: ids)
            .limit(5)
            .get();
    setState(() {
      alerts = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Future<void> fetchTasks() async {
    if (patients.isEmpty) {
      setState(() => tasks = []);
      return;
    }
    final ids = patients.map((p) => p['uid']).toList();
    final snapshot =
        await FirebaseFirestore.instance
            .collection('tasks')
            .where('patient_id', whereIn: ids)
            .get();
    setState(() {
      tasks = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Future<void> fetchDailyEvents() async {
    if (patients.isEmpty) {
      setState(() => dailyEvents = []);
      return;
    }
    final today = DateTime.now();
    final todayStr =
        "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    List<Map<String, dynamic>> allEvents = [];
    for (final patient in patients) {
      final uid = patient['uid'];
      // Hydration
      final hydrationSnapshot =
          await FirebaseFirestore.instance
              .collection('hydration_logs')
              .where('patient_id', isEqualTo: uid)
              .where('date', isEqualTo: todayStr)
              .get();
      if (hydrationSnapshot.docs.isEmpty) {
        // If time passed, create missed log
        final now = DateTime.now();
        final expectedTimes = [8, 12, 16, 20]; // 8h, 12h, 16h, 20h
        for (final hour in expectedTimes) {
          final eventTime = DateTime(today.year, today.month, today.day, hour);
          if (now.isAfter(eventTime)) {
            // Check if log exists for this period
            final period = hour;
            final periodLog =
                await FirebaseFirestore.instance
                    .collection('hydration_logs')
                    .where('patient_id', isEqualTo: uid)
                    .where('date', isEqualTo: todayStr)
                    .where('period', isEqualTo: period)
                    .get();
            if (periodLog.docs.isEmpty) {
              await FirebaseFirestore.instance
                  .collection('hydration_logs')
                  .add({
                    'patient_id': uid,
                    'date': todayStr,
                    'period': period,
                    'status': 'missed',
                    'created_at': Timestamp.now(),
                  });
              allEvents.add({
                'type': 'hydration',
                'patient_id': uid,
                'period': period,
                'status': 'missed',
              });
            }
          }
        }
      } else {
        for (final doc in hydrationSnapshot.docs) {
          allEvents.add({
            'type': 'hydration',
            'patient_id': uid,
            'period': doc['period'],
            'status': doc['status'],
          });
        }
      }
      // Nutrition
      final nutritionSnapshot =
          await FirebaseFirestore.instance
              .collection('nutrition_logs')
              .where('patient_id', isEqualTo: uid)
              .where('date', isEqualTo: todayStr)
              .get();
      if (nutritionSnapshot.docs.isEmpty) {
        final now = DateTime.now();
        final expectedTimes = [7, 12, 19]; // café, almoço, jantar
        for (final hour in expectedTimes) {
          final eventTime = DateTime(today.year, today.month, today.day, hour);
          if (now.isAfter(eventTime)) {
            final period = hour;
            final periodLog =
                await FirebaseFirestore.instance
                    .collection('nutrition_logs')
                    .where('patient_id', isEqualTo: uid)
                    .where('date', isEqualTo: todayStr)
                    .where('period', isEqualTo: period)
                    .get();
            if (periodLog.docs.isEmpty) {
              await FirebaseFirestore.instance
                  .collection('nutrition_logs')
                  .add({
                    'patient_id': uid,
                    'date': todayStr,
                    'period': period,
                    'status': 'missed',
                    'created_at': Timestamp.now(),
                  });
              allEvents.add({
                'type': 'nutrition',
                'patient_id': uid,
                'period': period,
                'status': 'missed',
              });
            }
          }
        }
      } else {
        for (final doc in nutritionSnapshot.docs) {
          allEvents.add({
            'type': 'nutrition',
            'patient_id': uid,
            'period': doc['period'],
            'status': doc['status'],
          });
        }
      }
      // Check-in
      final checkinSnapshot =
          await FirebaseFirestore.instance
              .collection('checkin_logs')
              .where('patient_id', isEqualTo: uid)
              .where('date', isEqualTo: todayStr)
              .get();
      if (checkinSnapshot.docs.isEmpty) {
        final now = DateTime.now();
        final expectedTimes = [9, 18]; // manhã, tarde
        for (final hour in expectedTimes) {
          final eventTime = DateTime(today.year, today.month, today.day, hour);
          if (now.isAfter(eventTime)) {
            final period = hour;
            final periodLog =
                await FirebaseFirestore.instance
                    .collection('checkin_logs')
                    .where('patient_id', isEqualTo: uid)
                    .where('date', isEqualTo: todayStr)
                    .where('period', isEqualTo: period)
                    .get();
            if (periodLog.docs.isEmpty) {
              await FirebaseFirestore.instance.collection('checkin_logs').add({
                'patient_id': uid,
                'date': todayStr,
                'period': period,
                'status': 'missed',
                'created_at': Timestamp.now(),
              });
              allEvents.add({
                'type': 'checkin',
                'patient_id': uid,
                'period': period,
                'status': 'missed',
              });
            }
          }
        }
      } else {
        for (final doc in checkinSnapshot.docs) {
          allEvents.add({
            'type': 'checkin',
            'patient_id': uid,
            'period': doc['period'],
            'status': doc['status'],
          });
        }
      }
    }
    setState(() {
      dailyEvents = allEvents;
    });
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

  String _weekday(int weekday) {
    switch (weekday) {
      case 1:
        return "Monday";
      case 2:
        return "Tuesday";
      case 3:
        return "Wednesday";
      case 4:
        return "Thursday";
      case 5:
        return "Friday";
      case 6:
        return "Saturday";
      case 7:
        return "Sunday";
      default:
        return "";
    }
  }

  void _showAddTaskDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    DateTime? selectedDate;
    TimeOfDay? selectedTime;
    final TextEditingController dateController = TextEditingController();
    final TextEditingController timeController = TextEditingController();
    String? selectedPatientId =
        patients.isNotEmpty ? patients.first['uid'] : null;

    showDialog(
      context: context,
      builder:
          (_) => StatefulBuilder(
            builder:
                (context, setState) => Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  backgroundColor: const Color(0xFFF7FAFC),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 38,
                            backgroundColor: const Color(0xFF2F8369),
                            child: Icon(
                              Icons.add_task,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Add New Task',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2F8369),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Fill in the details below to add a new task.',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 22),
                          // Dropdown para selecionar o paciente
                          DropdownButtonFormField<String>(
                            value: selectedPatientId,
                            decoration: InputDecoration(
                              labelText: 'Select Older Adult *',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            items:
                                patients.map((p) {
                                  return DropdownMenuItem<String>(
                                    value: p['uid'],
                                    child: Text(p['name']),
                                  );
                                }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedPatientId = value;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: nameController,
                            style: const TextStyle(fontSize: 20),
                            decoration: InputDecoration(
                              labelText: 'Task Name *',
                              labelStyle: const TextStyle(
                                fontSize: 18,
                                color: Colors.black87,
                              ),
                              prefixIcon: const Icon(
                                Icons.edit,
                                color: Color(0xFF2F8369),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: descController,
                            maxLines: 3,
                            style: const TextStyle(fontSize: 18),
                            decoration: InputDecoration(
                              labelText: 'Description',
                              labelStyle: const TextStyle(
                                fontSize: 17,
                                color: Colors.black87,
                              ),
                              prefixIcon: const Icon(
                                Icons.notes,
                                color: Color(0xFF2F8369),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () async {
                                    final pickedDate = await showDatePicker(
                                      context: context,
                                      initialDate:
                                          selectedDate ?? DateTime.now(),
                                      firstDate: DateTime(2000),
                                      lastDate: DateTime(2100),
                                    );
                                    if (pickedDate != null) {
                                      setState(() {
                                        selectedDate = pickedDate;
                                        dateController.text =
                                            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                                      });
                                    }
                                  },
                                  child: AbsorbPointer(
                                    child: TextField(
                                      controller: dateController,
                                      readOnly: true,
                                      style: const TextStyle(fontSize: 18),
                                      decoration: InputDecoration(
                                        labelText: 'Date *',
                                        labelStyle: const TextStyle(
                                          fontSize: 17,
                                          color: Colors.black87,
                                        ),
                                        prefixIcon: const Icon(
                                          Icons.calendar_today,
                                          color: Color(0xFF2F8369),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        filled: true,
                                        fillColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () async {
                                    final pickedTime = await showTimePicker(
                                      context: context,
                                      initialTime:
                                          selectedTime ?? TimeOfDay.now(),
                                    );
                                    if (pickedTime != null) {
                                      setState(() {
                                        selectedTime = pickedTime;
                                        timeController.text = pickedTime.format(
                                          context,
                                        );
                                      });
                                    }
                                  },
                                  child: AbsorbPointer(
                                    child: TextField(
                                      controller: timeController,
                                      readOnly: true,
                                      style: const TextStyle(fontSize: 18),
                                      decoration: InputDecoration(
                                        labelText: 'Hour',
                                        labelStyle: const TextStyle(
                                          fontSize: 17,
                                          color: Colors.black87,
                                        ),
                                        prefixIcon: const Icon(
                                          Icons.access_time,
                                          color: Color(0xFF2F8369),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        filled: true,
                                        fillColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                icon: const Icon(
                                  Icons.cancel,
                                  color: Colors.black54,
                                ),
                                label: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                  ),
                                ),
                                onPressed: () => Navigator.of(context).pop(),
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.grey.shade200,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 22,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              ElevatedButton.icon(
                                icon: const Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Add Task',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2F8369),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () async {
                                  if (nameController.text.trim().isEmpty ||
                                      selectedDate == null ||
                                      selectedPatientId == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Name, Date and Older Adult are required.',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                    return;
                                  }
                                  if (selectedTime != null) {
                                    final dateTime = DateTime(
                                      selectedDate!.year,
                                      selectedDate!.month,
                                      selectedDate!.day,
                                      selectedTime!.hour,
                                      selectedTime!.minute,
                                    );
                                    await FirebaseFirestore.instance
                                        .collection('tasks')
                                        .add({
                                          'name': nameController.text.trim(),
                                          'description':
                                              descController.text.trim(),
                                          'date': Timestamp.fromDate(dateTime),
                                          'patient_id': selectedPatientId,
                                          'status': 'pending',
                                        });
                                    Navigator.of(context).pop();
                                    // Mensagem de confirmação após adicionar a task
                                    final patientName =
                                        patients.firstWhere(
                                          (p) => p['uid'] == selectedPatientId,
                                          orElse: () => {'name': 'o paciente'},
                                        )['name'];
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Task added to $patientName task list!',
                                        ),
                                        backgroundColor: Colors.green,
                                        duration: const Duration(seconds: 3),
                                      ),
                                    );
                                    fetchAll();
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
    );
  }

  void _showAddMedicationDialog() {
    // Placeholder para evitar erro de getter não definido
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Add Medication'),
            content: const Text(
              'Medication creation not implemented in this mockup.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _showAddPatientDialog() {
    final TextEditingController emailController = TextEditingController();
    String? errorText;
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 350),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.green,
                        child: Icon(
                          Icons.person_add,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Add Older Adult',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Enter the email of the older adult you want to add to your family list.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 15, color: Colors.black54),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: 'Older Adult Email',
                          prefixIcon: const Icon(Icons.email),
                          border: const OutlineInputBorder(),
                          errorText: errorText,
                        ),
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (_) {
                          if (errorText != null)
                            setModalState(() => errorText = null);
                        },
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            icon: const Icon(
                              Icons.cancel,
                              color: Colors.black54,
                            ),
                            label: const Text(
                              'Cancel',
                              style: TextStyle(color: Colors.black),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.grey.shade200,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            icon:
                                isLoading
                                    ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                    : const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                    ),
                            label: const Text(
                              'Link',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed:
                                isLoading
                                    ? null
                                    : () async {
                                      final email = emailController.text.trim();
                                      if (email.isEmpty) {
                                        setModalState(
                                          () =>
                                              errorText =
                                                  'Please enter an email.',
                                        );
                                        return;
                                      }
                                      if (!RegExp(
                                        r"^[\w\.-]+@[\w\.-]+\.\w+",
                                      ).hasMatch(email)) {
                                        setModalState(
                                          () =>
                                              errorText =
                                                  'Enter a valid email.',
                                        );
                                        return;
                                      }
                                      setModalState(() => isLoading = true);

                                      final result =
                                          await FirebaseFirestore.instance
                                              .collection('users')
                                              .where('email', isEqualTo: email)
                                              .limit(1)
                                              .get();

                                      if (result.docs.isEmpty ||
                                          result.docs.first['role'] !=
                                              'older_adult') {
                                        setModalState(() {
                                          isLoading = false;
                                          errorText = 'Older adult not found.';
                                        });
                                        return;
                                      }

                                      final userId = result.docs.first.id;
                                      final familyId = _auth.currentUser!.uid;

                                      final existingRelation =
                                          await FirebaseFirestore.instance
                                              .collection('family_patients')
                                              .where(
                                                'family_id',
                                                isEqualTo: familyId,
                                              )
                                              .where(
                                                'patient_id',
                                                isEqualTo: userId,
                                              )
                                              .limit(1)
                                              .get();

                                      if (existingRelation.docs.isNotEmpty) {
                                        setModalState(() {
                                          isLoading = false;
                                          errorText =
                                              'This older adult is already linked to you.';
                                        });
                                        return;
                                      }

                                      await FirebaseFirestore.instance
                                          .collection('family_patients')
                                          .add({
                                            'family_id': familyId,
                                            'patient_id': userId,
                                          });

                                      setModalState(() => isLoading = false);
                                      Navigator.of(context).pop();
                                      fetchAll();
                                    },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayStr =
        "${_weekday(today.weekday)}, " +
        "${today.day.toString().padLeft(2, '0')}/${today.month.toString().padLeft(2, '0')}/${today.year}";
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
                Navigator.pushNamed(context, '/family_dashboard');
              },
              child: Text(
                'Dashboard',
                style: TextStyle(
                  color:
                      ModalRoute.of(context)?.settings.name ==
                              '/family_dashboard'
                          ? Colors.blue
                          : Colors.black,
                ),
              ),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/manage_patients_family');
              },
              child: Text(
                'Family Members',
                style: TextStyle(
                  color:
                      ModalRoute.of(context)?.settings.name ==
                              '/manage_patients_family'
                          ? Colors.blue
                          : Colors.black,
                ),
              ),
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
                      'family_id',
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
                      // Mark all as read when opened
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
                        final type = data['type'] ?? 'default';
                        final timestamp = data['timestamp'];
                        final docRef = doc.reference;
                        String timeString = '';
                        if (timestamp is Timestamp) {
                          final time = timestamp.toDate();
                          timeString =
                              '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
                        }
                        IconData icon;
                        Color iconColor;
                        switch (type) {
                          case 'alert':
                            icon = Icons.warning_amber_rounded;
                            iconColor = Colors.red;
                            break;
                          case 'task':
                            icon = Icons.check_circle_outline;
                            iconColor = Colors.green;
                            break;
                          case 'hydration':
                            icon = Icons.local_drink;
                            iconColor = Colors.blue;
                            break;
                          default:
                            icon = Icons.notifications;
                            iconColor = Colors.grey;
                        }
                        return PopupMenuItem(
                          child: ListTile(
                            leading: Icon(icon, color: iconColor),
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
                                Navigator.pop(context);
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
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
        child: Column(
          children: [
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good Morning, $familyName!',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 22,
                      ),
                    ),
                    Text(
                      todayStr,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _showAddPatientDialog,
                      icon: const Icon(
                        Icons.person_add,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: const Text(
                        'Add Family Member',
                        style: TextStyle(fontSize: 13),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        minimumSize: const Size(0, 32),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton.icon(
                      onPressed: _showAddMedicationDialog,
                      icon: const Icon(
                        Icons.medication,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: const Text(
                        'Add Medication',
                        style: TextStyle(fontSize: 13),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        minimumSize: const Size(0, 32),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton.icon(
                      onPressed: _showAddTaskDialog,
                      icon: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: const Text(
                        'Add Task',
                        style: TextStyle(fontSize: 13),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        minimumSize: const Size(0, 32),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Primeira linha: Family Members | Recent Alerts
            Expanded(
              flex: 1,
              child: Row(
                children: [
                  // Family Members
                  Expanded(
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.only(right: 10, bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Family Members',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 140,
                              child:
                                  patients.isEmpty
                                      ? const Center(
                                        child: Text(
                                          'No family members linked.',
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      )
                                      : ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: patients.length,
                                        separatorBuilder:
                                            (context, _) =>
                                                const SizedBox(width: 18),
                                        itemBuilder: (context, idx) {
                                          final p = patients[idx];
                                          return Container(
                                            width: 120,
                                            height: 130,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black12,
                                                  blurRadius: 3,
                                                  offset: Offset(0, 2),
                                                ),
                                              ],
                                              border: Border.all(
                                                color: Colors.grey.shade200,
                                              ),
                                            ),
                                            child: Column(
                                              children: [
                                                ClipRRect(
                                                  borderRadius:
                                                      const BorderRadius.vertical(
                                                        top: Radius.circular(
                                                          14,
                                                        ),
                                                      ),
                                                  child:
                                                      p['image']
                                                              .toString()
                                                              .startsWith(
                                                                'http',
                                                              )
                                                          ? Image.network(
                                                            p['image'],
                                                            height: 70,
                                                            width:
                                                                double.infinity,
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
                                                            height: 70,
                                                            width:
                                                                double.infinity,
                                                            fit: BoxFit.cover,
                                                          ),
                                                ),
                                                Expanded(
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 6,
                                                          horizontal: 6,
                                                        ),
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          p['name'],
                                                          textAlign:
                                                              TextAlign.center,
                                                          maxLines: 1,
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                fontSize: 16,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          height: 2,
                                                        ),
                                                        Text(
                                                          'Age: ${p['age']}',
                                                          style:
                                                              const TextStyle(
                                                                color:
                                                                    Colors.grey,
                                                                fontSize: 14,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Recent Alerts
                  Expanded(
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.only(left: 10, bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Recent Alerts',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child:
                                  alerts.isEmpty
                                      ? const Center(
                                        child: Text(
                                          'No recent alerts.',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 16,
                                          ),
                                        ),
                                      )
                                      : ListView.builder(
                                        itemCount: alerts.length,
                                        itemBuilder: (context, idx) {
                                          final alert = alerts[idx];
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 4.0,
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.warning,
                                                  size: 18,
                                                  color: Colors.red,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    alert['message'] ?? '',
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Segunda linha: Today's Tasks (3/4) | Summary (1/4)
            Expanded(
              flex: 1,
              child: Row(
                children: [
                  // Today's Tasks
                  Expanded(
                    flex: 3,
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.only(right: 10, top: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Today's Tasks",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child:
                                  tasks.isEmpty
                                      ? const Center(
                                        child: Text(
                                          'No tasks for today.',
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      )
                                      : LayoutBuilder(
                                        builder: (context, constraints) {
                                          return SingleChildScrollView(
                                            scrollDirection: Axis.vertical,
                                            child: SizedBox(
                                              width: constraints.maxWidth,
                                              child: DataTable(
                                                columnSpacing:
                                                    constraints.maxWidth * 0.06,
                                                horizontalMargin: 0,
                                                headingRowHeight: 44,
                                                columns: const [
                                                  DataColumn(
                                                    label: Text(
                                                      'Task',
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: Text(
                                                      'Type',
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: Text(
                                                      'Family Member',
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: Text(
                                                      'Time',
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: Text(
                                                      'Status',
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                                rows:
                                                    tasks.map((t) {
                                                      IconData icon;
                                                      Color color;
                                                      Color rowColor;
                                                      String statusText;
                                                      String typeText;
                                                      switch ((t['status'] ??
                                                              '')
                                                          .toLowerCase()) {
                                                        case 'missed':
                                                          icon =
                                                              Icons
                                                                  .warning_amber_rounded;
                                                          color = Colors.red;
                                                          statusText = 'Missed';
                                                          rowColor = Colors.red
                                                              .withOpacity(
                                                                0.07,
                                                              );
                                                          break;
                                                        case 'hydration':
                                                          icon =
                                                              Icons.local_drink;
                                                          color = Colors.blue;
                                                          statusText = 'Done';
                                                          rowColor = Colors.blue
                                                              .withOpacity(
                                                                0.07,
                                                              );
                                                          break;
                                                        case 'nutrition':
                                                          icon =
                                                              Icons.restaurant;
                                                          color = Colors.green;
                                                          statusText = 'Done';
                                                          rowColor = Colors
                                                              .green
                                                              .withOpacity(
                                                                0.07,
                                                              );
                                                          break;
                                                        case 'confirmed':
                                                          icon =
                                                              Icons
                                                                  .check_circle_outline;
                                                          color = Colors.green;
                                                          statusText = 'Done';
                                                          rowColor = Colors
                                                              .green
                                                              .withOpacity(
                                                                0.07,
                                                              );
                                                          break;
                                                        default:
                                                          icon = Icons.task_alt;
                                                          color = Colors.orange;
                                                          statusText =
                                                              'Pending';
                                                          rowColor = Colors
                                                              .orange
                                                              .withOpacity(
                                                                0.07,
                                                              );
                                                      }
                                                      if ((t['status'] ?? '')
                                                                  .toLowerCase() ==
                                                              'hydration' ||
                                                          (t['name'] ?? '')
                                                              .toString()
                                                              .toLowerCase()
                                                              .contains(
                                                                'hydration',
                                                              )) {
                                                        typeText = 'Hydration';
                                                      } else if ((t['status'] ??
                                                                      '')
                                                                  .toLowerCase() ==
                                                              'nutrition' ||
                                                          (t['name'] ?? '')
                                                              .toString()
                                                              .toLowerCase()
                                                              .contains(
                                                                'nutrition',
                                                              )) {
                                                        typeText = 'Nutrition';
                                                      } else if ((t['name'] ??
                                                              '')
                                                          .toString()
                                                          .toLowerCase()
                                                          .contains(
                                                            'check-in',
                                                          )) {
                                                        typeText = 'Check-in';
                                                      } else {
                                                        typeText = 'Other';
                                                      }
                                                      return DataRow(
                                                        color:
                                                            MaterialStateProperty.resolveWith<
                                                              Color?
                                                            >((
                                                              Set<MaterialState>
                                                              states,
                                                            ) {
                                                              return rowColor;
                                                            }),
                                                        cells: [
                                                          DataCell(
                                                            Row(
                                                              children: [
                                                                Icon(
                                                                  icon,
                                                                  color: color,
                                                                  size: 22,
                                                                ),
                                                                const SizedBox(
                                                                  width: 10,
                                                                ),
                                                                Expanded(
                                                                  child: Text(
                                                                    t['name'] ??
                                                                        '',
                                                                    style: const TextStyle(
                                                                      fontSize:
                                                                          17,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          DataCell(
                                                            Text(
                                                              typeText,
                                                              style: TextStyle(
                                                                fontSize: 16,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: color,
                                                              ),
                                                            ),
                                                          ),
                                                          DataCell(
                                                            Text(
                                                              patients.firstWhere(
                                                                (p) =>
                                                                    p['uid'] ==
                                                                    t['patient_id'],
                                                                orElse:
                                                                    () => {
                                                                      'name':
                                                                          '-',
                                                                    },
                                                              )['name'],
                                                              style:
                                                                  const TextStyle(
                                                                    fontSize:
                                                                        17,
                                                                  ),
                                                            ),
                                                          ),
                                                          DataCell(
                                                            Text(
                                                              t['time'] ?? '-',
                                                              style:
                                                                  const TextStyle(
                                                                    fontSize:
                                                                        17,
                                                                  ),
                                                            ),
                                                          ),
                                                          DataCell(
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        12,
                                                                    vertical: 6,
                                                                  ),
                                                              decoration: BoxDecoration(
                                                                color: color
                                                                    .withOpacity(
                                                                      0.18,
                                                                    ),
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      6,
                                                                    ),
                                                              ),
                                                              child: Text(
                                                                statusText,
                                                                style: TextStyle(
                                                                  color: color,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  fontSize: 16,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      );
                                                    }).toList(),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Summary
                  Expanded(
                    flex: 1,
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.only(left: 10, top: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Summary',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                              ),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Check-ins Today',
                              style: TextStyle(fontSize: 16),
                            ),
                            Text(
                              '4 / 5',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text('Medications', style: TextStyle(fontSize: 16)),
                            Text(
                              '12 / 15',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text('SOS', style: TextStyle(fontSize: 16)),
                            Text(
                              '0',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
