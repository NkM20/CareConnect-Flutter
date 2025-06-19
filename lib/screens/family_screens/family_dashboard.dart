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
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchAll();
  }

  Future<void> fetchAll() async {
    try {
      await fetchPatients();
      await fetchAlerts();
      await fetchTasks();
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

    final relationSnapshot = await FirebaseFirestore.instance
        .collection('family_patients')
        .where('family_id', isEqualTo: currentUser.uid)
        .get();

    final patientIds = relationSnapshot.docs.map((doc) => doc['patient_id']).toList();

    if (patientIds.isEmpty) {
      setState(() {
        patients = [];
      });
      return;
    }

    final userSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .where(FieldPath.documentId, whereIn: patientIds)
        .get();

    setState(() {
      patients = userSnapshot.docs.map((doc) {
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
    final snapshot = await FirebaseFirestore.instance
        .collection('alerts')
        .where('patient_id', whereIn: ids)
        .orderBy('date', descending: true)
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
    final snapshot = await FirebaseFirestore.instance
        .collection('tasks')
        .where('patient_id', whereIn: ids)
        .get();
    setState(() {
      tasks = snapshot.docs.map((doc) => doc.data()).toList();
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
    String? selectedPatientId = patients.isNotEmpty ? patients.first['uid'] : null;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
                    child: Icon(Icons.add_task, color: Colors.white, size: 40),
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
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 22),
                  // Dropdown para selecionar o paciente
                  DropdownButtonFormField<String>(
                    value: selectedPatientId,
                    decoration: InputDecoration(
                      labelText: 'Select Older Adult *',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: patients.map((p) {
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
                      labelStyle: const TextStyle(fontSize: 18, color: Colors.black87),
                      prefixIcon: const Icon(Icons.edit, color: Color(0xFF2F8369)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                      labelStyle: const TextStyle(fontSize: 17, color: Colors.black87),
                      prefixIcon: const Icon(Icons.notes, color: Color(0xFF2F8369)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                              initialDate: selectedDate ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              setState(() {
                                selectedDate = pickedDate;
                                dateController.text = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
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
                                labelStyle: const TextStyle(fontSize: 17, color: Colors.black87),
                                prefixIcon: const Icon(Icons.calendar_today, color: Color(0xFF2F8369)),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                              initialTime: selectedTime ?? TimeOfDay.now(),
                            );
                            if (pickedTime != null) {
                              setState(() {
                                selectedTime = pickedTime;
                                timeController.text = pickedTime.format(context);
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
                                labelStyle: const TextStyle(fontSize: 17, color: Colors.black87),
                                prefixIcon: const Icon(Icons.access_time, color: Color(0xFF2F8369)),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                        icon: const Icon(Icons.cancel, color: Colors.black54),
                        label: const Text('Cancel', style: TextStyle(fontSize: 18, color: Colors.black)),
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle, color: Colors.white),
                        label: const Text('Add Task', style: TextStyle(fontSize: 20, color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2F8369),
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () async {
                          if (nameController.text.trim().isEmpty || selectedDate == null || selectedPatientId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Name, Date and Older Adult are required.'), backgroundColor: Colors.red),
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
                            await FirebaseFirestore.instance.collection('tasks').add({
                              'name': nameController.text.trim(),
                              'description': descController.text.trim(),
                              'date': Timestamp.fromDate(dateTime),
                              'patient_id': selectedPatientId,
                              'status': 'pending',
                            });
                            Navigator.of(context).pop();
                            // Mensagem de confirmação após adicionar a task
                            final patientName = patients.firstWhere(
                              (p) => p['uid'] == selectedPatientId,
                              orElse: () => {'name': 'o paciente'},
                            )['name'];
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Task added to $patientName task list!'),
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
      ));
  }

  void _showAddMedicationDialog() {
    // Placeholder para evitar erro de getter não definido
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Medication'),
        content: const Text('Medication creation not implemented in this mockup.'),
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
                          if (errorText != null) setModalState(() => errorText = null);
                        },
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.cancel, color: Colors.black54),
                            label: const Text('Cancel', style: TextStyle(color: Colors.black)),
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.grey.shade200,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            icon: isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.check, color: Colors.white),
                            label: const Text('Link', style: TextStyle(fontSize: 16, color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: isLoading
                                ? null
                                : () async {
                                    final email = emailController.text.trim();
                                    if (email.isEmpty) {
                                      setModalState(() => errorText = 'Please enter an email.');
                                      return;
                                    }
                                    if (!RegExp(r"^[\w\.-]+@[\w\.-]+\.\w+").hasMatch(email)) {
                                      setModalState(() => errorText = 'Enter a valid email.');
                                      return;
                                    }
                                    setModalState(() => isLoading = true);

                                    final result = await FirebaseFirestore.instance
                                        .collection('users')
                                        .where('email', isEqualTo: email)
                                        .limit(1)
                                        .get();

                                    if (result.docs.isEmpty || result.docs.first['role'] != 'older_adult') {
                                      setModalState(() {
                                        isLoading = false;
                                        errorText = 'Older adult not found.';
                                      });
                                      return;
                                    }

                                    final userId = result.docs.first.id;
                                    final familyId = _auth.currentUser!.uid;

                                    final existingRelation = await FirebaseFirestore.instance
                                        .collection('family_patients')
                                        .where('family_id', isEqualTo: familyId)
                                        .where('patient_id', isEqualTo: userId)
                                        .limit(1)
                                        .get();

                                    if (existingRelation.docs.isNotEmpty) {
                                      setModalState(() {
                                        isLoading = false;
                                        errorText = 'This older adult is already linked to you.';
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
              ));
            },
          );
        },
      );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayStr =
        "${_weekday(today.weekday)}, ${today.day.toString().padLeft(2, '0')}/${today.month.toString().padLeft(2, '0')}/${today.year}";

    // Example summary stats (replace with real calculations if needed)
    final int checkinsDone = 4;
    final int checkinsTotal = 5;
    final int medicationsDone = 12;
    final int medicationsTotal = 15;
    final int sosCount = 0;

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
                  color: ModalRoute.of(context)?.settings.name == '/family_dashboard'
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
                'Patients',
                style: TextStyle(
                  color: ModalRoute.of(context)?.settings.name == '/manage_patients_family'
                      ? Colors.blue
                      : Colors.black,
                ),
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
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () {
              Navigator.pushNamed(context, '/home_screen');
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Good Morning${patients.isNotEmpty ? ', ${FirebaseAuth.instance.currentUser?.displayName ?? ''}' : ''}',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                todayStr,
                                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: _showAddTaskDialog,
                                    icon: const Icon(Icons.add_task, color: Colors.white),
                                    label: const Text('Add Task', style: TextStyle(color: Colors.white)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton.icon(
                                    onPressed: _showAddMedicationDialog,
                                    icon: const Icon(Icons.medication, color: Colors.white),
                                    label: const Text('Add Medication', style: TextStyle(color: Colors.white)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton.icon(
                                    onPressed: _showAddPatientDialog,
                                    icon: const Icon(Icons.person_add, color: Colors.white),
                                    label: const Text('Add Patient', style: TextStyle(color: Colors.white)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.indigo,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 32),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Recent Alerts',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                              const SizedBox(height: 8),
                              if (alerts.isEmpty)
                                const Text('No recent alerts.', style: TextStyle(color: Colors.grey)),
                              ...alerts.map((alert) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('● ', style: TextStyle(fontSize: 18)),
                                        Expanded(
                                          child: Text(
                                            '${alert['message'] ?? ''}${alert['date'] != null ? ' (${alert['date']})' : ''}',
                                            style: const TextStyle(fontSize: 15),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    // Family Members registered
                    const Text(
                      'Family Members registered',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 120,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: patients.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 18),
                        itemBuilder: (context, idx) {
                          final p = patients[idx];
                          return Container(
                            width: 160,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey.shade300, width: 1.5),
                              color: Colors.white,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  flex: 60,
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                                    child: p['image'].toString().startsWith('http')
                                        ? Image.network(
                                            p['image'],
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) =>
                                                Image.asset('assets/images/default-profile-picture.png', fit: BoxFit.cover),
                                          )
                                        : Image.asset(
                                            p['image'],
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p['name'],
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Age: ${p['age']}',
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Divider(color: Colors.grey.shade300, thickness: 1),
                    const SizedBox(height: 18),
                    // Tasks and Summary
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tasks Table
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Today's Tasks",
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Table(
                                columnWidths: const {
                                  0: FlexColumnWidth(2),
                                  1: FlexColumnWidth(2),
                                  2: FlexColumnWidth(1),
                                  3: FlexColumnWidth(1),
                                },
                                border: TableBorder.symmetric(
                                  inside: BorderSide(color: Colors.grey.shade300),
                                ),
                                children: [
                                  TableRow(
                                    decoration: BoxDecoration(color: Colors.grey.shade200),
                                    children: const [
                                      Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Text('Task', style: TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Text('Family Member', style: TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Text('Time', style: TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                  ...tasks.take(4).map((task) {
                                    final status = (task['status'] ?? '').toString().toLowerCase();
                                    Color statusColor;
                                    String statusText;
                                    if (status == 'completed' || status == 'taken') {
                                      statusColor = Colors.green;
                                      statusText = 'Completed';
                                    } else if (status == 'pending') {
                                      statusColor = Colors.orange;
                                      statusText = 'Pending';
                                    } else if (status == 'failed' || status == 'missed') {
                                      statusColor = Colors.red;
                                      statusText = 'Failed';
                                    } else {
                                      statusColor = Colors.grey;
                                      statusText = status.isNotEmpty ? status[0].toUpperCase() + status.substring(1) : '-';
                                    }
                                    return TableRow(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(task['name'] ?? '-'),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(
                                            patients.firstWhere(
                                              (p) => p['uid'] == task['patient_id'],
                                              orElse: () => {'name': '-'},
                                            )['name'],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(task['time'] ?? '-'),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: statusColor.withOpacity(0.15),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              statusText,
                                              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 32),
                        // Summary
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Summary',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Check-ins Today'),
                                        const SizedBox(height: 4),
                                        Text(
                                          '$checkinsDone / $checkinsTotal',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 40,
                                    color: Colors.grey.shade300,
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Medications'),
                                        const SizedBox(height: 4),
                                        Text(
                                          '$medicationsDone / $medicationsTotal',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              const Text('SOS'),
                              const SizedBox(height: 4),
                              Text(
                                '$sosCount',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
