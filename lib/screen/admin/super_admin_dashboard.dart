import 'package:flutter/material.dart';
import '../../controllers/complaint_controller.dart';
import '../../models/complaint_model.dart';
import '../../screen/user/auth_service.dart' show AuthService, AppSession;
import '../../utils/app_routes.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  final ComplaintController _controller = ComplaintController();
  String _selectedStatus = "All Status";
  String _selectedCategory = "All Categories";
  String _searchQuery = "";

  static const List<String> _statuses = [
    "All Status",
    "Pending",
    "Reviewed",
    "Resolved",
    "Rejected",
  ];

  static const List<String> _categories = [
    "All Categories",
    "Student",
    "Teacher",
    "Administration",
    "Security",
    "Maintenance",
    "Cleaning Staff",
    "Plumber",
    "Electrician",
    "Lab Staff",
    "Library",
    "Canteen",
    "Transport",
    "Hostel",
    "IT Support",
    "Other",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
      body: Column(
        children: [
          /// HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              top: 55,
              left: 20,
              right: 20,
              bottom: 25,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff8B0000), Color(0xffB71C1C)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Super Admin Dashboard",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppSession.current?.name ?? "Super Admin",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: _logout,
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          /// DASHBOARD STATS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FutureBuilder<Map<String, int>>(
              future: _controller.getCounts(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 90,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final counts = snapshot.data ?? {};
                final total = counts.values.fold(0, (a, b) => a + b);

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _card("Total", total, Icons.message, Colors.red),
                      _card(
                        "Pending",
                        counts["Pending"] ?? 0,
                        Icons.schedule,
                        Colors.orange,
                      ),
                      _card(
                        "Reviewed",
                        counts["Reviewed"] ?? 0,
                        Icons.visibility,
                        Colors.blue,
                      ),
                      _card(
                        "Resolved",
                        counts["Resolved"] ?? 0,
                        Icons.check_circle,
                        Colors.green,
                      ),
                      _card(
                        "Rejected",
                        counts["Rejected"] ?? 0,
                        Icons.cancel,
                        Colors.red,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 15),

          /// SEARCH BAR
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: "Search complaints...",
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
            ),
          ),

          const SizedBox(height: 12),

          /// FILTERS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _dropdown(
                    _selectedStatus,
                    _statuses,
                    (v) => setState(() => _selectedStatus = v ?? "All Status"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _dropdown(
                    _selectedCategory,
                    _categories,
                    (v) => setState(
                      () => _selectedCategory = v ?? "All Categories",
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          /// COMPLAINTS LIST
          Expanded(
            child: StreamBuilder<List<Complaint>>(
              stream: _controller.streamAllComplaints(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      "Error: ${snapshot.error}",
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                final complaints = snapshot.data ?? [];
                if (complaints.isEmpty) {
                  return const Center(child: Text("No complaints yet"));
                }

                // Filter based on search and filters
                final filtered = complaints.where((c) {
                  final matchesStatus =
                      _selectedStatus == "All Status" ||
                      c.status == _selectedStatus;
                  final matchesCategory =
                      _selectedCategory == "All Categories" ||
                      c.category == _selectedCategory;
                  final matchesSearch =
                      _searchQuery.isEmpty ||
                      c.title.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      );

                  return matchesStatus && matchesCategory && matchesSearch;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text("No matching complaints"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final complaint = filtered[index];
                    return GestureDetector(
                      onTap: () => _showComplaintDetail(complaint),
                      child: _complaintTile(complaint),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// COMPLAINT TILE
  Widget _complaintTile(Complaint complaint) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          complaint.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              "By ${complaint.name} • ${complaint.category}",
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: _statusColor(complaint.status).withOpacity(.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                complaint.status,
                style: TextStyle(
                  color: _statusColor(complaint.status),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// SHOW DETAIL DIALOG
  void _showComplaintDetail(Complaint complaint) {
    final replyController = TextEditingController(text: complaint.adminReply);
    String selectedStatus = complaint.status;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Complaint Details"),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                complaint.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "From: ${complaint.name}",
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                "Phone: ${complaint.phone}",
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                "Category: ${complaint.category}",
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              const Text(
                "Description:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(complaint.description),
              const SizedBox(height: 16),
              DropdownButton<String>(
                value: selectedStatus,
                isExpanded: true,
                items: _statuses
                    .skip(1)
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) {
                  selectedStatus = v ?? complaint.status;
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: replyController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: "Admin Reply",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await _controller.updateStatus(
                complaintId: complaint.id,
                newStatus: selectedStatus,
              );
              await _controller.addAdminReply(
                complaintId: complaint.id,
                reply: replyController.text,
              );
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Complaint updated")),
                );
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  /// STATUS COLOR
  Color _statusColor(String status) {
    switch (status) {
      case "Reviewed":
        return Colors.blue;
      case "Resolved":
        return Colors.green;
      case "Rejected":
        return Colors.red;
      case "Pending":
      default:
        return Colors.orange;
    }
  }

  /// CARD
  Widget _card(String title, int count, IconData icon, Color color) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(
            count.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// DROPDOWN
  Widget _dropdown(
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: const SizedBox(),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final auth = AuthService();
      await auth.signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }
}
