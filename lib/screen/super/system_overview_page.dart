import 'package:flutter/material.dart';
import '../../controllers/complaint_controller.dart';
import '../../models/complaint_model.dart';
import '../../models/admin_log_model.dart';
import '../../widgets/app_background.dart';

class SystemOverviewPage extends StatefulWidget {
  const SystemOverviewPage({super.key});

  @override
  State<SystemOverviewPage> createState() => _SystemOverviewPageState();
}

class _SystemOverviewPageState extends State<SystemOverviewPage> {
  final ComplaintController _controller = ComplaintController();
  late Future<Map<String, int>> _userStatsFuture;

  @override
  void initState() {
    super.initState();
    _userStatsFuture = _controller.getUserStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: FutureBuilder<Map<String, int>>(
              future: _userStatsFuture,
              builder: (context, userStatsSnap) {
                final userStats = userStatsSnap.data ?? {'Total': 0, 'Students': 0, 'Admins': 0};
                
                return StreamBuilder<List<Complaint>>(
                  stream: _controller.streamAllComplaints(),
                  builder: (context, complaintSnap) {
                    final complaints = complaintSnap.data ?? [];
                    final int totalComplaints = complaints.length;
                    final int pending = complaints.where((c) => c.status == 'Pending').length;
                    final int reviewed = complaints.where((c) => c.status == 'Reviewed').length;
                    final int resolved = complaints.where((c) => c.status == 'Resolved').length;
                    final int rejected = complaints.where((c) => c.status == 'Rejected').length;
                    
                    final resolutionRate = totalComplaints == 0 ? 0 : (resolved / totalComplaints * 100).toInt();

                    // Calculate category breakdown
                    final Map<String, int> categoryCounts = {};
                    for (var c in complaints) {
                      categoryCounts[c.category] = (categoryCounts[c.category] ?? 0) + 1;
                    }

                    return StreamBuilder<List<AdminLog>>(
                      stream: _controller.streamAdminLogs(),
                      builder: (context, adminLogsSnap) {
                        final adminLogs = adminLogsSnap.data ?? [];
                        final int actionsHandled = adminLogs.length;

                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                          child: Column(
                            children: [
                              // Top Analytics Cards
                              _AnalyticsCard(
                                title: "Total Users",
                                value: "${userStats['Total']}",
                                subtitle: "${userStats['Students']} students, ${userStats['Admins']} admins",
                                icon: Icons.people_outline_rounded,
                                accentColor: const Color(0xFFB71C1C),
                              ),
                              _AnalyticsCard(
                                title: "Total Suggestions",
                                value: "$totalComplaints",
                                subtitle: "All time submissions",
                                icon: Icons.chat_bubble_outline_rounded,
                                accentColor: const Color(0xFF1E88E5),
                              ),
                              _AnalyticsCard(
                                title: "Pending Review",
                                value: "$pending",
                                subtitle: "Awaiting admin action",
                                icon: Icons.access_time_rounded,
                                accentColor: const Color(0xFFFBC02D),
                              ),
                              _AnalyticsCard(
                                title: "Resolution Rate",
                                value: "$resolutionRate%",
                                subtitle: "$resolved of $totalComplaints resolved",
                                icon: Icons.trending_up_rounded,
                                accentColor: const Color(0xFF43A047),
                              ),

                              const SizedBox(height: 24),

                              // Status Distribution Section
                              _buildSectionContainer(
                                title: "Status Distribution",
                                icon: Icons.insights_rounded,
                                child: Column(
                                  children: [
                                    _StatusTile(
                                      label: "Pending",
                                      count: "$pending",
                                      percent: "${totalComplaints == 0 ? 0 : (pending/totalComplaints*100).toInt()}%",
                                      color: Colors.amber,
                                      bg: const Color(0xFFFFF8E1),
                                    ),
                                    _StatusTile(
                                      label: "Reviewed",
                                      count: "$reviewed",
                                      percent: "${totalComplaints == 0 ? 0 : (reviewed/totalComplaints*100).toInt()}%",
                                      color: Colors.blue,
                                      bg: const Color(0xFFE3F2FD),
                                    ),
                                    _StatusTile(
                                      label: "Resolved",
                                      count: "$resolved",
                                      percent: "${totalComplaints == 0 ? 0 : (resolved/totalComplaints*100).toInt()}%",
                                      color: Colors.green,
                                      bg: const Color(0xFFE8F5E9),
                                    ),
                                    _StatusTile(
                                      label: "Rejected",
                                      count: "$rejected",
                                      percent: "${totalComplaints == 0 ? 0 : (rejected/totalComplaints*100).toInt()}%",
                                      color: Colors.red,
                                      bg: const Color(0xFFFFEBEE),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Category Breakdown Section
                              _buildSectionContainer(
                                title: "Category Breakdown",
                                icon: Icons.bar_chart_rounded,
                                child: categoryCounts.isEmpty 
                                    ? const Padding(
                                        padding: EdgeInsets.symmetric(vertical: 20),
                                        child: Center(child: Text("No data yet.", style: TextStyle(color: Colors.grey))),
                                      )
                                    : Column(
                                        children: categoryCounts.entries.map((e) => _CategoryProgress(
                                          label: e.key,
                                          count: e.value,
                                          total: totalComplaints,
                                          color: const Color(0xFFB71C1C),
                                        )).toList(),
                                      ),
                              ),

                              const SizedBox(height: 24),

                              // Admin Activity Section
                              _buildSectionContainer(
                                title: "Admin Activity Overview",
                                icon: Icons.admin_panel_settings_outlined,
                                child: Column(
                                  children: [
                                    _ActivityBox(
                                      label: "Active Admins",
                                      count: "${userStats['Admins']}",
                                      color: const Color(0xFF6A1B9A),
                                      bg: const Color(0xFFF3E5F5),
                                    ),
                                    _ActivityBox(
                                      label: "Actions Handled by Admins",
                                      count: "$actionsHandled",
                                      color: const Color(0xFF1565C0),
                                      bg: const Color(0xFFE3F2FD),
                                    ),
                                    _ActivityBox(
                                      label: "Awaiting Admin Action",
                                      count: "$pending",
                                      color: const Color(0xFFE65100),
                                      bg: const Color(0xFFFFF3E0),
                                    ),
                                  ],
                                ),
                              ),
                              

                              
                              const SizedBox(height: 40),
                            ],
                          ),
                        );
                      }
                    );
                  }
                );
              }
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
        bottom: 30,
      ),
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button removed for Bottom Navigation
          const SizedBox(height: 20),
          const Text(
            "System Overview",
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            "Complete system analytics and performance monitoring",
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionContainer({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.18),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Colors.black87),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

// ── Sub-Widgets ──────────────────────────────────────────────────────────────

class _AnalyticsCard extends StatelessWidget {
  final String title, value, subtitle;
  final IconData icon;
  final Color accentColor;

  const _AnalyticsCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border(left: BorderSide(color: accentColor, width: 4)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.18),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accentColor, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  final String label, count, percent;
  final Color color, bg;

  const _StatusTile({
    required this.label,
    required this.count,
    required this.percent,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.lens, size: 10, color: color),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          Text(
            count,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 18,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            percent,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

class _CategoryProgress extends StatelessWidget {
  final String label;
  final int count, total;
  final Color color;

  const _CategoryProgress({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "$count (${(count / total * 100).toInt()}%)",
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: count / total,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityBox extends StatelessWidget {
  final String label, count;
  final Color color, bg;

  const _ActivityBox({
    required this.label,
    required this.count,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}
