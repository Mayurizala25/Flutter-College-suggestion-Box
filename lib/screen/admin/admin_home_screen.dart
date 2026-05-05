import 'package:flutter/material.dart';
import '../../controllers/complaint_controller.dart';
import '../../models/complaint_model.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({Key? key}) : super(key: key);

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final ComplaintController _controller = ComplaintController();

  void _showUpdateDialog(Complaint complaint) {
    final _replyController = TextEditingController(text: complaint.adminReply);
    String selectedStatus = complaint.status;
    final List<String> statuses = ['Pending', 'Reviewed', 'Resolved', 'Rejected'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Manage Complaint"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: statuses.contains(selectedStatus) ? selectedStatus : 'Pending',
                      decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                      items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (val) => setState(() => selectedStatus = val!),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _replyController,
                      decoration: const InputDecoration(labelText: 'Admin Reply', border: OutlineInputBorder()),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      if (selectedStatus != complaint.status) {
                        await _controller.updateStatus(complaintId: complaint.id, newStatus: selectedStatus);
                      }
                      if (_replyController.text != complaint.adminReply) {
                        await _controller.addAdminReply(complaintId: complaint.id, reply: _replyController.text);
                      }
                      if (mounted) Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Error: ${e.toString()}")),
                      );
                    }
                  },
                  child: const Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: StreamBuilder<List<Complaint>>(
        stream: _controller.streamAllComplaints(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No complaints found."));
          }

          final complaints = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: complaints.length,
            itemBuilder: (context, index) {
              final complaint = complaints[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              complaint.title,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Chip(
                            label: Text(
                              complaint.status,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                            backgroundColor: _getStatusColor(complaint.status),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text("By: ${complaint.name} (${complaint.phone})", style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text("User ID: ${complaint.userId}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 8),
                      Text(complaint.description),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => _showUpdateDialog(complaint),
                          child: const Text("Manage Status & Reply"),
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Reviewed': return Colors.orange;
      case 'Resolved': return Colors.green;
      case 'Rejected': return Colors.red;
      default: return Colors.grey;
    }
  }
}
