import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key});

  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _filteredUsers = [];
  int _currentPage = 0;
  final int _rowsPerPage = 10;
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  String _sortColumn = 'name';
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
      _filteredUsers = List.from(_users);
      _isLoading = false;
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredUsers = _users.where((user) {
        final name = (user['name'] ?? '').toString().toLowerCase();
        final email = (user['email'] ?? '').toString().toLowerCase();
        return name.contains(query) || email.contains(query);
      }).toList();
      _currentPage = 0;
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

  // Função para ordenar os utilizadores
  List<Map<String, dynamic>> _sortUsers(List<Map<String, dynamic>> users) {
    List<Map<String, dynamic>> sorted = List.from(users);
    sorted.sort((a, b) {
      int cmp;
      switch (_sortColumn) {
        case 'name':
          cmp = (a['name'] ?? '').toString().toLowerCase().compareTo((b['name'] ?? '').toString().toLowerCase());
          break;
        case 'email':
          cmp = (a['email'] ?? '').toString().toLowerCase().compareTo((b['email'] ?? '').toString().toLowerCase());
          break;
        case 'role':
          cmp = (a['role'] ?? '').toString().toLowerCase().compareTo((b['role'] ?? '').toString().toLowerCase());
          break;
        case 'last_login':
          DateTime? ad, bd;
          var av = a['last_login'], bv = b['last_login'];
          if (av is Timestamp) ad = av.toDate();
          else if (av is DateTime) ad = av;
          else if (av != null) ad = DateTime.tryParse(av.toString());
          if (bv is Timestamp) bd = bv.toDate();
          else if (bv is DateTime) bd = bv;
          else if (bv != null) bd = DateTime.tryParse(bv.toString());
          cmp = (ad ?? DateTime(1970)).compareTo(bd ?? DateTime(1970));
          break;
        default:
          cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final int totalPages = (_filteredUsers.length / _rowsPerPage).ceil();
    final List<Map<String, dynamic>> paginatedUsers = _filteredUsers.skip(_currentPage * _rowsPerPage).take(_rowsPerPage).toList();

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
            Row(
              children: [
                const Text(
                  'Users List',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                // Remove the Create Admin button from here
              ],
            ),
            const SizedBox(height: 16),
            // Search bar full width with filter button and create admin at the end
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by name or email',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.filter_list),
                  tooltip: 'Filter by role',
                  onSelected: (role) {
                    setState(() {
                      if (role == 'all') {
                        _filteredUsers = List.from(_users);
                      } else {
                        _filteredUsers = _users.where((user) => user['role'] == role).toList();
                      }
                      _currentPage = 0;
                    });
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'all',
                      child: Row(
                        children: const [
                          Icon(Icons.list, color: Colors.grey, size: 20),
                          SizedBox(width: 8),
                          Text('All Roles'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'admin',
                      child: Row(
                        children: const [
                          Icon(Icons.admin_panel_settings, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Admin'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'caregiver',
                      child: Row(
                        children: const [
                          Icon(Icons.health_and_safety, color: Colors.blue, size: 20),
                          SizedBox(width: 8),
                          Text('Caregiver'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'family',
                      child: Row(
                        children: const [
                          Icon(Icons.family_restroom, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Text('Family Member'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'older_adult',
                      child: Row(
                        children: const [
                          Icon(Icons.elderly, color: Colors.brown, size: 20),
                          SizedBox(width: 8),
                          Text('Older Adult'),
                        ],
                      ),
                    ),
                  ],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 22),
                    label: const Text('Create Admin', style: TextStyle(color: Colors.white, fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo, // Changed from red to indigo
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      _showCreateAdminDialog(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('users').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final users = snapshot.data!.docs;
                  List<Map<String, dynamic>> allUsers = users.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    data['uid'] = doc.id;
                    return data;
                  }).toList();

                  // Aplica filtros de pesquisa e role
                  List<Map<String, dynamic>> filtered = allUsers;
                  final query = _searchController.text.toLowerCase();
                  if (query.isNotEmpty) {
                    filtered = filtered.where((user) {
                      final name = (user['name'] ?? '').toString().toLowerCase();
                      final email = (user['email'] ?? '').toString().toLowerCase();
                      return name.contains(query) || email.contains(query);
                    }).toList();
                  }
                  // Se quiseres manter o filtro de role, adapta aqui

                  // Ordena os utilizadores
                  final sortedUsers = _sortUsers(filtered);

                  final int totalPages = (sortedUsers.length / _rowsPerPage).ceil();
                  final List<Map<String, dynamic>> paginatedUsers = sortedUsers.skip(_currentPage * _rowsPerPage).take(_rowsPerPage).toList();

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                          child: DataTable(
                            sortColumnIndex: _getSortColumnIndex(),
                            sortAscending: _sortAscending,
                            columns: [
                              DataColumn(
                                label: _buildSortableColumnLabel('Name', 'name'),
                                onSort: (columnIndex, ascending) {
                                  setState(() {
                                    _sortColumn = 'name';
                                    _sortAscending = ascending;
                                  });
                                },
                              ),
                              DataColumn(
                                label: _buildSortableColumnLabel('Email', 'email'),
                                onSort: (columnIndex, ascending) {
                                  setState(() {
                                    _sortColumn = 'email';
                                    _sortAscending = ascending;
                                  });
                                },
                              ),
                              DataColumn(
                                label: _buildSortableColumnLabel('Role', 'role'),
                                onSort: (columnIndex, ascending) {
                                  setState(() {
                                    _sortColumn = 'role';
                                    _sortAscending = ascending;
                                  });
                                },
                              ),
                              DataColumn(
                                label: _buildSortableColumnLabel('Last Login', 'last_login'),
                                onSort: (columnIndex, ascending) {
                                  setState(() {
                                    _sortColumn = 'last_login';
                                    _sortAscending = ascending;
                                  });
                                },
                              ),
                              const DataColumn(
                                label: Text('Action', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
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
                  );
                },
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
            TextButton.icon(
              icon: const Icon(Icons.cancel, color: Colors.black54),
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.black,
                backgroundColor: Colors.grey.shade300,
              ),
              label: const Text('Cancel'),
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

  void _showCreateAdminDialog(BuildContext context) {
    final _emailController = TextEditingController();
    final _passwordController = TextEditingController();
    final _nameController = TextEditingController();
    final _formKey = GlobalKey<FormState>();
    bool isLoading = false;
    bool showPassword = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              padding: const EdgeInsets.all(28),
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.indigo,
                    child: Icon(Icons.admin_panel_settings, color: Colors.white, size: 38),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Create Admin',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Fill in the details below to create a new admin account.',
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Name',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val == null || val.isEmpty) return 'Enter name';
                            if (!RegExp(r"^[A-Za-zÀ-ÿ\s'-]+$").hasMatch(val)) {
                              return 'Name must not contain numbers or symbols';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email),
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val == null || val.isEmpty) return 'Enter email';
                            if (!RegExp(r"^[\w\.-]+@[\w\.-]+\.\w+$").hasMatch(val)) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: !showPassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                showPassword ? Icons.visibility : Icons.visibility_off,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  showPassword = !showPassword;
                                });
                              },
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.isEmpty) return 'Enter password';
                            if (val.length < 6) return 'Min 6 characters';
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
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
                        label: const Text(
                          'Create',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: isLoading
                            ? null
                            : () async {
                                if (!_formKey.currentState!.validate()) return;
                                setState(() => isLoading = true);
                                try {
                                  final cred = await FirebaseFirestore.instance
                                      .runTransaction((transaction) async {
                                    final userCred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
                                      email: _emailController.text.trim(),
                                      password: _passwordController.text.trim(),
                                    );
                                    await FirebaseFirestore.instance.collection('users').doc(userCred.user!.uid).set({
                                      'name': _nameController.text.trim(),
                                      'email': _emailController.text.trim(),
                                      'role': 'admin',
                                      'uid': userCred.user!.uid,
                                      'created_at': FieldValue.serverTimestamp(),
                                    });
                                    return userCred;
                                  });
                                  if (context.mounted) {
                                    Navigator.of(context).pop();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Admin created successfully!'), backgroundColor: Colors.green),
                                    );
                                    _fetchUsers();
                                  }
                                } on FirebaseAuthException catch (e) {
                                  setState(() => isLoading = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.message ?? 'Error'), backgroundColor: Colors.red),
                                  );
                                } catch (e) {
                                  setState(() => isLoading = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Unexpected error'), backgroundColor: Colors.red),
                                  );
                                }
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
  }

  // Helper para mostrar o ícone de ordenação
  Widget _buildSortableColumnLabel(String label, String column) {
    return InkWell(
      onTap: () {
        setState(() {
          if (_sortColumn == column) {
            _sortAscending = !_sortAscending;
          } else {
            _sortColumn = column;
            _sortAscending = true;
          }
        });
      },
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          if (_sortColumn == column)
            Icon(
              _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 16,
              color: Colors.blueGrey,
            ),
        ],
      ),
    );
  }

  // Helper para DataTable sortColumnIndex
  int? _getSortColumnIndex() {
    switch (_sortColumn) {
      case 'name':
        return 0;
      case 'email':
        return 1;
      case 'role':
        return 2;
      case 'last_login':
        return 3;
      default:
        return null;
    }
  }
}
