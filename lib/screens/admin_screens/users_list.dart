import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key});

  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  List<Map<String, dynamic>> _users = [];
  int _currentPage = 0;
  final int _rowsPerPage = 10;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    final snapshot = await FirebaseFirestore.instance.collection('users').get();
    setState(() {
      _users = snapshot.docs.map((doc) {
        final data = doc.data();
        data['uid'] = doc.id;
        return data;
      }).toList();
      _isLoading = false;
    });
  }

  Future<void> _toggleAdmin(int globalIndex, bool isAdmin) async {
    final user = _users[globalIndex];
    final newRole = isAdmin ? 'older_adult' : 'admin';
    await FirebaseFirestore.instance.collection('users').doc(user['uid']).update({'role': newRole});
    setState(() {
      _users[globalIndex]['role'] = newRole;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAdmin
              ? 'Admin privileges revoked successfully!'
              : 'User successfully made an admin!',
        ),
        backgroundColor: isAdmin ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> _deleteUser(int globalIndex) async {
    final user = _users[globalIndex];
    await FirebaseFirestore.instance.collection('users').doc(user['uid']).delete();
    setState(() {
      _users.removeAt(globalIndex);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('User deleted successfully!'),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalPages = (_users.length / _rowsPerPage).ceil();
    final List<Map<String, dynamic>> paginatedUsers = _users.skip(_currentPage * _rowsPerPage).take(_rowsPerPage).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFD9D9D9),
        title: Row(
          children: [
            const Text(
              'Care',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const Text(
              'Connect',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/admin_dashboard');
              },
              child: const Text('Dashboard', style: TextStyle(color: Colors.black)),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: () {},
              child: const Text('Users List', style: TextStyle(color: Colors.blue)),
            ),
            const Spacer(),
          ],
        ),
        actions: [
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
              'Users List',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Column(
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('Name', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Role', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Last Login', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.bold))),
                              ],
                              rows: paginatedUsers.asMap().entries.map((entry) {
                                final index = entry.key;
                                final user = entry.value;
                                final role = (user['role'] ?? '').toString();
                                String displayRole;
                                Icon roleIcon;
                                if (role == 'admin') {
                                  displayRole = 'Admin';
                                  roleIcon = const Icon(Icons.admin_panel_settings, color: Colors.red, size: 20);
                                } else if (role == 'family') {
                                  displayRole = 'Family Member';
                                  roleIcon = const Icon(Icons.family_restroom, color: Colors.green, size: 20);
                                } else if (role == 'caregiver') {
                                  displayRole = 'Caregiver';
                                  roleIcon = const Icon(Icons.health_and_safety, color: Colors.blue, size: 20);
                                } else if (role == 'older_adult') {
                                  displayRole = 'Old Adult';
                                  roleIcon = const Icon(Icons.elderly, color: Colors.brown, size: 20);
                                } else if (role.isEmpty) {
                                  displayRole = 'No Role';
                                  roleIcon = const Icon(Icons.help_outline, color: Colors.grey, size: 20);
                                } else {
                                  displayRole = 'Unknown Role';
                                  roleIcon = const Icon(Icons.help_outline, color: Colors.grey, size: 20);
                                }

                                // Formatar o last_login
                                String lastLoginStr = '-';
                                final lastLogin = user['last_login'];
                                if (lastLogin != null) {
                                  DateTime dt;
                                  if (lastLogin is Timestamp) {
                                    dt = lastLogin.toDate();
                                  } else if (lastLogin is DateTime) {
                                    dt = lastLogin;
                                  } else {
                                    dt = DateTime.tryParse(lastLogin.toString()) ?? DateTime(1970);
                                  }
                                  lastLoginStr =
                                      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} '
                                      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                                }

                                return DataRow(cells: [
                                  DataCell(Text(user['name'] ?? '')),
                                  DataCell(Text(user['email'] ?? '')),
                                  DataCell(Row(
                                    children: [
                                      roleIcon,
                                      const SizedBox(width: 6),
                                      Text(displayRole),
                                    ],
                                  )),
                                  DataCell(Text(lastLoginStr)),
                                  DataCell(
                                    ElevatedButton(
                                      onPressed: () {
                                        _showConfirmationDialog(
                                          context,
                                          'Delete User',
                                          'Are you sure you want to delete this user? This action cannot be undone.',
                                          () async {
                                            final globalIndex = _currentPage * _rowsPerPage + index;
                                            await _deleteUser(globalIndex);
                                            Navigator.of(context).pop();
                                          },
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      ),
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ]);
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: _currentPage > 0
                                    ? () {
                                        setState(() {
                                          _currentPage--;
                                        });
                                      }
                                    : null,
                                icon: const Icon(Icons.arrow_back),
                              ),
                              Text('Page ${_currentPage + 1} of $totalPages'),
                              IconButton(
                                onPressed: _currentPage < totalPages - 1
                                    ? () {
                                        setState(() {
                                          _currentPage++;
                                        });
                                      }
                                    : null,
                                icon: const Icon(Icons.arrow_forward),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmationDialog(
      BuildContext context, String title, String message, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Column(
            children: [
              const Icon(Icons.warning, size: 48, color: Colors.orange),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.black,
                backgroundColor: Colors.grey.shade300,
              ),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
