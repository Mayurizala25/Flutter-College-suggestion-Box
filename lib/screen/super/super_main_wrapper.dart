import 'package:flutter/material.dart';
import 'super_dashboard.dart';
import 'monitor_suggestions_page.dart';
import 'manage_users_page.dart';
import 'admin_logs_page.dart';
import 'system_overview_page.dart';

class SuperMainWrapper extends StatefulWidget {
  const SuperMainWrapper({super.key});

  @override
  State<SuperMainWrapper> createState() => _SuperMainWrapperState();
}

class _SuperMainWrapperState extends State<SuperMainWrapper> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const SuperDashboard(),
    const MonitorSuggestionsPage(),
    const ManageUsersPage(),
    const AdminLogsPage(),
    const SystemOverviewPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.black87,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white30,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_rounded),
              label: 'Complaints',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_rounded),
              label: 'Users',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              label: 'Logs',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_rounded),
              label: 'Overview',
            ),
          ],
        ),
      ),
    );
  }
}
