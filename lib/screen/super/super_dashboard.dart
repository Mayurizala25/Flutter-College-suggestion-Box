// super/super_dashboard.dart
import 'package:flutter/material.dart';
import 'manage_users_page.dart';
import 'system_overview_page.dart';
import 'monitor_suggestions_page.dart';
import '../user/login_screen.dart';
import '../../controllers/complaint_controller.dart';
import '../../models/complaint_model.dart';
import '../user/auth_service.dart' show AppSession;
import '../../widgets/app_background.dart';

class SuperDashboard extends StatefulWidget {
  const SuperDashboard({super.key});

  @override
  State<SuperDashboard> createState() => _SuperDashboardState();
}

class _SuperDashboardState extends State<SuperDashboard> {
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
            // ── HEADER ──────────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Super Admin\nDashboard",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "HOD / Director Control Panel - Welcome, ${AppSession.current?.name ?? 'Admin'}!",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                      Future.delayed(Duration.zero, () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Logout Successful"),
                            backgroundColor: Colors.green,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.18),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.white.withOpacity(0.25)),
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text(
                      "Logout",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── BODY ────────────────────────────────────────────────────────
            Expanded(
              child: StreamBuilder<List<Complaint>>(
                stream: _controller.streamAllComplaints(),
                builder: (context, snapshot) {
                  final complaints = snapshot.data ?? [];
                  
                  final int pending = complaints.where((c) => c.status == 'Pending').length;
                  final int reviewed = complaints.where((c) => c.status == 'Reviewed').length;
                  final int resolved = complaints.where((c) => c.status == 'Resolved').length;
                  
                  final recentComplaints = complaints.take(4).toList();
                  
                  final double resolutionRate = complaints.isEmpty 
                      ? 0 
                      : (resolved / complaints.length) * 100;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Stat Cards ──────────────────────────────────────────
                        FutureBuilder<Map<String, int>>(
                          future: _userStatsFuture,
                          builder: (context, userStatsSnap) {
                            final stats = userStatsSnap.data ?? {'Total': 0, 'Students': 0, 'Admins': 0};
                            return Column(
                              children: [
                                _statCard(
                                  "${stats['Total']}",
                                  "Total Users",
                                  "All registered users",
                                  Icons.people_alt_rounded,
                                  const Color(0xFFB71C1C),
                                ),
                                _statCard(
                                  "${stats['Students']}",
                                  "Total Students",
                                  "Active students",
                                  Icons.school_rounded,
                                  const Color(0xFF1565C0),
                                ),
                                _statCard(
                                  "${stats['Admins']}",
                                  "Total Admins",
                                  "System administrators",
                                  Icons.manage_accounts_rounded,
                                  const Color(0xFF6A1B9A),
                                ),
                              ],
                            );
                          }
                        ),
                        _statCard(
                          "${complaints.length}",
                          "Total Suggestions",
                          "All submissions",
                          Icons.chat_bubble_rounded,
                          const Color(0xFF2E7D32),
                        ),
                        _statCard(
                          "$pending",
                          "Pending",
                          "Awaiting admin review",
                          Icons.access_time_rounded,
                          const Color(0xFFE65100),
                        ),
                        _statCard(
                          "$resolved",
                          "Resolved",
                          "Completed by admin",
                          Icons.check_circle_rounded,
                          const Color(0xFF00695C),
                        ),

                        const SizedBox(height: 28),

                        // ── Quick Access Panels ─────────────────────────────────
                        const Text(
                          "Quick Access Panels",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),

                        _accessCard(
                          context,
                          title: "Manage Users",
                          subtitle:
                              "View and manage all users, promote or demote roles",
                          icon: Icons.manage_accounts_rounded,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9C27B0), Color(0xFF6A1B9A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ManageUsersPage(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _accessCard(
                          context,
                          title: "System Overview",
                          subtitle:
                              "Monitor overall system activity and performance",
                          icon: Icons.bar_chart_rounded,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1976D2), Color(0xFF1565C0)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SystemOverviewPage(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _accessCard(
                          context,
                          title: "Monitor Suggestions",
                          subtitle: "View all suggestions and admin activity",
                          icon: Icons.remove_red_eye_rounded,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFC62828), Color(0xFF8B0000)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MonitorSuggestionsPage(),
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        // ── Suggestion Activity ─────────────────────────────────
                        _sectionCard(
                          title: "Suggestion Activity",
                          titleIcon: Icons.trending_up_rounded,
                          titleIconColor: const Color(0xFFB71C1C),
                          child: Column(
                            children: [
                              _activityRow(
                                icon: Icons.access_time_rounded,
                                label: "Pending Review",
                                count: "$pending",
                                color: const Color(0xFFE65100),
                                bg: const Color(0xFFFFF8E1),
                              ),
                              const SizedBox(height: 10),
                              _activityRow(
                                icon: Icons.remove_red_eye_rounded,
                                label: "Under Review",
                                count: "$reviewed",
                                color: const Color(0xFF1565C0),
                                bg: const Color(0xFFE3F2FD),
                              ),
                              const SizedBox(height: 10),
                              _activityRow(
                                icon: Icons.check_circle_rounded,
                                label: "Resolved",
                                count: "$resolved",
                                color: const Color(0xFF2E7D32),
                                bg: const Color(0xFFE8F5E9),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ── Recent Submissions ──────────────────────────────────
                        _sectionCard(
                          title: "Recent Submissions",
                          titleIcon: Icons.chat_bubble_outline_rounded,
                          titleIconColor: const Color(0xFFB71C1C),
                          child: recentComplaints.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Center(child: Text("No submissions yet.", style: TextStyle(color: Colors.grey))),
                                )
                              : Column(
                                  children: recentComplaints.map((c) {
                                    Color sColor = Colors.orange;
                                    Color sBg = const Color(0xFFFFF3E0);
                                    if (c.status == 'Resolved') {
                                      sColor = const Color(0xFF2E7D32);
                                      sBg = const Color(0xFFE8F5E9);
                                    } else if (c.status == 'Reviewed') {
                                      sColor = const Color(0xFF1565C0);
                                      sBg = const Color(0xFFE3F2FD);
                                    } else if (c.status == 'Rejected') {
                                      sColor = const Color(0xFFC62828);
                                      sBg = const Color(0xFFFFEBEE);
                                    }
                                    
                                    return Column(
                                      children: [
                                        _submissionRow(
                                          c.title,
                                          c.name.isNotEmpty ? c.name : "Anonymous",
                                          c.status.toLowerCase(),
                                          sColor,
                                          sBg,
                                        ),
                                        if (c != recentComplaints.last) _divider(),
                                      ],
                                    );
                                  }).toList(),
                                ),
                        ),

                        const SizedBox(height: 16),

                        // ── System Status ───────────────────────────────────────
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2E7D32),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    "System Status",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "All systems functioning normally",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "${resolutionRate.toStringAsFixed(0)}%",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 24,
                                    ),
                                  ),
                                  const Text(
                                    "Resolution Rate",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),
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

  // ── Stat Card ─────────────────────────────────────────────────────────────
  Widget _statCard(
    String value,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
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
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Access Card ────────────────────────────────────────────────────────────
  Widget _accessCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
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
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section Card ───────────────────────────────────────────────────────────
  Widget _sectionCard({
    required String title,
    required IconData titleIcon,
    required Color titleIconColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
              Icon(titleIcon, color: titleIconColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  // ── Activity Row ───────────────────────────────────────────────────────────
  Widget _activityRow({
    required IconData icon,
    required String label,
    required String count,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          Text(
            count,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  // ── Submission Row ─────────────────────────────────────────────────────────
  Widget _submissionRow(
    String title,
    String user,
    String status,
    Color statusColor,
    Color statusBg,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  user,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: Color(0xFFF0F0F0));
}
