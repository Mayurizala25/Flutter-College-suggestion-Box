import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../controllers/complaint_controller.dart';
import '../../screen/user/auth_service.dart' show AppSession;
import '../../widgets/app_background.dart';

// ── Data Model ────────────────────────────────────────────────────────────────
enum UserRole { superAdmin, admin, student }

class _User {
  final String uid;
  final String name;
  final String email;
  final Timestamp joined;
  UserRole role;

  _User({
    required this.uid,
    required this.name,
    required this.email,
    required this.joined,
    required this.role,
  });

  factory _User.fromMap(Map<String, dynamic> map) {
    UserRole parsedRole = UserRole.student;
    if (map['role'] == 'super') parsedRole = UserRole.superAdmin;
    if (map['role'] == 'admin') parsedRole = UserRole.admin;

    return _User(
      uid: map['uid'] ?? '',
      name: map['name'] ?? 'Unknown',
      email: map['email'] ?? 'No email',
      joined: map['createdAt'] ?? Timestamp.now(),
      role: parsedRole,
    );
  }
}

// ── Page ──────────────────────────────────────────────────────────────────────
class ManageUsersPage extends StatefulWidget {
  const ManageUsersPage({super.key});

  @override
  State<ManageUsersPage> createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  final ComplaintController _controller = ComplaintController();
  
  String _searchQuery = "";
  String _filterRole = "All";
  late Stream<List<Map<String, dynamic>>> _usersStream;

  @override
  void initState() {
    super.initState();
    _usersStream = _controller.streamAllUsers();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────
  void _delete(_User user) {
    if (user.uid == AppSession.current?.uid) {
      _toast("You cannot delete yourself!", Colors.red);
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Delete User",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text("Remove ${user.name} from the system entirely?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
            ),
            ),
            onPressed: () async {
              Navigator.pop(context); // Close dialog immediately
              try {
                await _controller.deleteUser(user.uid);
                if (mounted) _toast("${user.name} removed", Colors.red);
              } catch (e) {
                if (mounted) _toast("Failed to delete user", Colors.red);
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _changeRole(_User user) {
    if (user.uid == AppSession.current?.uid) {
      _toast("You cannot change your own role!", Colors.red);
      return;
    }

    String selectedRoleStr = user.role == UserRole.superAdmin ? 'super' : 
                             user.role == UserRole.admin ? 'admin' : 'student';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text(
              "Change Role",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Assign a new role for ${user.name}:"),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedRoleStr,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'student', child: Text('Student')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    DropdownMenuItem(value: 'super', child: Text('Super Admin')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setStateDialog(() => selectedRoleStr = val);
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () async {
                  Navigator.pop(context);
                  try {
                    await _controller.updateUserRole(user.uid, selectedRoleStr);
                    if (mounted) _toast("Role updated successfully", Colors.green);
                  } catch (e) {
                    if (mounted) _toast("Failed to update role", Colors.red);
                  }
                },
                child: const Text("Save"),
              ),
            ],
          );
        }
      ),
    );
  }

  void _toast(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  static _RoleMeta _meta(UserRole r) {
    switch (r) {
      case UserRole.superAdmin:
        return _RoleMeta(
          "Super Admin",
          const Color(0xFFB71C1C),
          const Color(0xFFFFEBEE),
          Icons.verified_user_rounded,
        );
      case UserRole.admin:
        return _RoleMeta(
          "Admin",
          const Color(0xFF6A1B9A),
          const Color(0xFFF3E5F5),
          Icons.admin_panel_settings_rounded,
        );
      case UserRole.student:
        return _RoleMeta(
          "Student",
          const Color(0xFF1565C0),
          const Color(0xFFE3F2FD),
          Icons.school_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: Column(
          children: [
            const _Header(),
            Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _usersStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                final allUsers = snapshot.data?.map((u) => _User.fromMap(u)).toList() ?? [];
                
                final filtered = allUsers.where((u) {
                  final matchSearch =
                      u.name.toLowerCase().contains(_searchQuery) ||
                      u.email.toLowerCase().contains(_searchQuery);
                  final matchRole =
                      _filterRole == "All" ||
                      (_filterRole == "Students" && u.role == UserRole.student) ||
                      (_filterRole == "Admins" && u.role == UserRole.admin) ||
                      (_filterRole == "Super Admins" && u.role == UserRole.superAdmin);
                  return matchSearch && matchRole;
                }).toList();

                final int studentCount = allUsers.where((u) => u.role == UserRole.student).length;
                final int adminCount = allUsers.where((u) => u.role == UserRole.admin).length;
                final int superCount = allUsers.where((u) => u.role == UserRole.superAdmin).length;

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatsScrollable(allUsers.length, studentCount, adminCount, superCount),
                      const SizedBox(height: 24),
                      _buildSearchFilter(),
                      const SizedBox(height: 22),
                      _buildListHeader(filtered.length),
                      const SizedBox(height: 14),
                      _buildUserList(filtered),
                    ],
                  ),
                );
              }
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildListHeader(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "$count User${count != 1 ? 's' : ''}",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        Text(
          "All Roles",
          style: const TextStyle(fontSize: 13, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildUserList(List<_User> users) {
    if (users.isEmpty) return _buildEmpty();
    return Column(
      children: users.map((u) {
        return _UserCard(
          user: u,
          meta: _meta(u.role),
          onDelete: () => _delete(u),
          onChangeRole: () => _changeRole(u),
        );
      }).toList(),
    );
  }

  Widget _buildStatsScrollable(int total, int students, int admins, int supers) {
    final stats = [
      _StatData(
        "Total",
        total.toString(),
        const Color(0xFFB71C1C),
        Icons.people_alt_rounded,
      ),
      _StatData(
        "Students",
        students.toString(),
        const Color(0xFF1565C0),
        Icons.school_rounded,
      ),
      _StatData(
        "Admins",
        admins.toString(),
        const Color(0xFF6A1B9A),
        Icons.admin_panel_settings_rounded,
      ),
      _StatData(
        "Super",
        supers.toString(),
        const Color(0xFFE65100),
        Icons.verified_user_rounded,
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(children: stats.map((s) => _StatTile(data: s)).toList()),
    );
  }

  Widget _buildSearchFilter() {
    return Column(
      children: [
        TextField(
          onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
          decoration: InputDecoration(
            hintText: "Search by name or email...",
            prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade400),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ["All", "Students", "Admins", "Super Admins"]
                .map(
                  (r) => _FilterChip(
                    label: r,
                    selected: _filterRole == r,
                    onTap: () => setState(() => _filterRole = r),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Text(
          "No users found",
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}

// ── Supporting Widgets ────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20,
        right: 20,
        bottom: 28,
      ),
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          // Back button removed for Bottom Navigation
          SizedBox(height: 18),
          Text(
            "Manage Users",
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            "View, remove, and manage user roles",
            style: TextStyle(color: Colors.white60, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

class _StatData {
  final String label, count;
  final Color color;
  final IconData icon;
  const _StatData(this.label, this.count, this.color, this.icon);
}

class _StatTile extends StatelessWidget {
  final _StatData data;
  const _StatTile({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 95,
      height: 100,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.18),
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(data.icon, color: data.color.withOpacity(0.6), size: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.count,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: data.color,
                ),
              ),
              Text(
                data.label,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFB71C1C) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFFB71C1C) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _RoleMeta {
  final String label;
  final Color color, bg;
  final IconData icon;
  const _RoleMeta(this.label, this.color, this.bg, this.icon);
}

class _UserCard extends StatelessWidget {
  final _User user;
  final _RoleMeta meta;
  final VoidCallback? onDelete;
  final VoidCallback? onChangeRole;

  const _UserCard({
    required this.user, 
    required this.meta, 
    this.onDelete,
    this.onChangeRole,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.18),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: meta.bg,
          child: Text(
            user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
            style: TextStyle(color: meta.color, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          user.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.email,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: onChangeRole,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: meta.bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(meta.icon, size: 12, color: meta.color),
                        const SizedBox(width: 4),
                        Text(
                          meta.label,
                          style: TextStyle(
                            color: meta.color,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.edit, size: 10, color: meta.color),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Joined ${DateFormat('MMM d, y').format(user.joined.toDate())}",
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, color: Colors.red),
        ),
      ),
    );
  }
}
