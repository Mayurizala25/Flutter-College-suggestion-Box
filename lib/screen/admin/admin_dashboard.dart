import 'package:flutter/material.dart';
import '../../controllers/complaint_controller.dart';
import '../../screen/user/auth_service.dart' show AuthService, AppSession;
import '../../utils/app_routes.dart';
import '../complaints/all_complaints_page.dart';
import '../complaints/pending_page.dart';
import '../complaints/reviewed_page.dart';
import '../complaints/resolved_page.dart';
import '../complaints/rejected_page.dart';
import '../../widgets/app_background.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with TickerProviderStateMixin {
  final ComplaintController _controller = ComplaintController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: Column(
          children: [
            /// HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: 15,
              ),
              child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Admin Dashboard",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppSession.current?.name ?? "Admin",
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

          /// TAB BAR
          Container(
            color: Colors.transparent,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              indicatorColor: Colors.white,
              tabs: const [
                Tab(text: "All"),
                Tab(text: "Pending"),
                Tab(text: "Reviewed"),
                Tab(text: "Resolved"),
                Tab(text: "Rejected"),
              ],
            ),
          ),

          /// TAB VIEWS
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                AllComplaintsPage(),
                PendingPage(),
                ReviewedPage(),
                ResolvedPage(),
                RejectedPage(),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  /// CARD
  Widget _card(String title, int count, IconData icon, Color color) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.18),
            blurRadius: 20,
            offset: Offset(0, 8),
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
