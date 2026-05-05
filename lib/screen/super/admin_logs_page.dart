import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../controllers/complaint_controller.dart';
import '../../models/admin_log_model.dart';
import '../../widgets/app_background.dart';

class AdminLogsPage extends StatefulWidget {
  const AdminLogsPage({super.key});

  @override
  State<AdminLogsPage> createState() => _AdminLogsPageState();
}

class _AdminLogsPageState extends State<AdminLogsPage> {
  final ComplaintController _controller = ComplaintController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: Column(
          children: [
            _buildHeader(context),
          Expanded(
            child: StreamBuilder<List<AdminLog>>(
              stream: _controller.streamAdminLogs(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                final logs = snapshot.data ?? [];
                
                if (logs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history_rounded, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          "No admin activity recorded yet.",
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  physics: const BouncingScrollPhysics(),
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return _LogCard(log: log);
                  },
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
          SizedBox(height: 18),
          Text(
            "Admin Activity Logs",
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            "Track all system modifications",
            style: TextStyle(color: Colors.white60, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  final AdminLog log;
  const _LogCard({required this.log});

  @override
  Widget build(BuildContext context) {
    final bool isDelete = log.action == 'delete' || log.action == 'user_deleted';
    final bool isReply = log.action == 'reply_added';
    final bool isRole = log.action == 'role_update';

    IconData icon = Icons.update_rounded;
    Color color = Colors.blue;
    Color bg = const Color(0xFFE3F2FD);
    String actionText = "updated status of";

    if (isDelete) {
      icon = Icons.delete_outline_rounded;
      color = const Color(0xFFD32F2F);
      bg = const Color(0xFFFFEBEE);
      actionText = "deleted";
    } else if (isReply) {
      icon = Icons.reply_rounded;
      color = const Color(0xFF2E7D32);
      bg = const Color(0xFFE8F5E9);
      actionText = "replied to";
    } else if (isRole) {
      icon = Icons.manage_accounts_rounded;
      color = const Color(0xFF6A1B9A);
      bg = const Color(0xFFF3E5F5);
      actionText = "updated role for";
    }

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
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 24),
        ),
        title: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.4),
            children: [
              TextSpan(text: "${log.adminName} ", style: const TextStyle(fontWeight: FontWeight.bold)),
              TextSpan(text: "$actionText "),
              TextSpan(text: "'${log.complaintTitle}'", style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            DateFormat('MMM d, y • h:mm a').format(log.timestamp.toDate()),
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ),
      ),
    );
  }
}
