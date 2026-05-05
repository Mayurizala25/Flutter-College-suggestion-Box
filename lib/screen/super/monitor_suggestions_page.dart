import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../controllers/complaint_controller.dart';
import '../../models/complaint_model.dart';
import '../admin/complaint_detail_page.dart';
import '../../widgets/app_background.dart';

// ─── Status Helpers ───────────────────────────────────────────────────────────

Color _statusColor(String status) {
  switch (status) {
    case 'Resolved':
      return const Color(0xFF22C55E);
    case 'Reviewed':
      return const Color(0xFF3B82F6);
    case 'Rejected':
      return const Color(0xFFEF4444);
    default:
      return const Color(0xFFF59E0B);
  }
}

Color _statusBg(String status) {
  switch (status) {
    case 'Resolved':
      return const Color(0xFFDCFCE7);
    case 'Reviewed':
      return const Color(0xFFDBEAFE);
    case 'Rejected':
      return const Color(0xFFFEE2E2);
    default:
      return const Color(0xFFFEF9C3);
  }
}

// ─── Monitor Suggestions Page ────────────────────────────────────────────────

class MonitorSuggestionsPage extends StatefulWidget {
  const MonitorSuggestionsPage({super.key});

  @override
  State<MonitorSuggestionsPage> createState() => _MonitorSuggestionsPageState();
}

class _MonitorSuggestionsPageState extends State<MonitorSuggestionsPage> {
  final ComplaintController _controller = ComplaintController();
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedStatus = 'All Status';
  String _selectedCategory = 'All Categories';
  String _searchQuery = '';

  final List<String> _statusOptions = [
    'All Status',
    'Pending',
    'Reviewed',
    'Resolved',
    'Rejected',
  ];

  late Stream<List<Complaint>> _complaintsStream;

  @override
  void initState() {
    super.initState();
    _complaintsStream = _controller.streamAllComplaints();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: Column(
        children: [
          _Header(),
          Expanded(
            child: StreamBuilder<List<Complaint>>(
              stream: _complaintsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final complaints = snapshot.data ?? [];
                
                // Categories
                final Set<String> cats = {'All Categories'};
                for (var c in complaints) {
                  if (c.category.isNotEmpty) cats.add(c.category);
                }
                final categoryOptions = cats.toList()..sort();
                
                // Filter
                final filtered = complaints.where((c) {
                  final matchSearch = _searchQuery.isEmpty ||
                      c.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                      c.description.toLowerCase().contains(_searchQuery.toLowerCase());
                  final matchStatus = _selectedStatus == 'All Status' || c.status == _selectedStatus;
                  final matchCat = _selectedCategory == 'All Categories' || c.category == _selectedCategory;
                  return matchSearch && matchStatus && matchCat;
                }).toList();

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatsRow(
                        total: complaints.length,
                        pending: complaints.where((s) => s.status == 'Pending').length,
                        reviewed: complaints.where((s) => s.status == 'Reviewed').length,
                        resolved: complaints.where((s) => s.status == 'Resolved').length,
                      ),
                      const SizedBox(height: 16),
                      _SearchBar(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                      const SizedBox(height: 10),
                      _StatusFilterButton(
                        selected: _selectedStatus,
                        options: _statusOptions,
                        onChanged: (v) => setState(() => _selectedStatus = v),
                      ),
                      const SizedBox(height: 10),
                      _CategoryDropdown(
                        selected: _selectedCategory,
                        options: categoryOptions,
                        onChanged: (v) => setState(
                          () => _selectedCategory = v ?? 'All Categories',
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'All Suggestions',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        'Monitor all student submissions and admin handling',
                        style: TextStyle(fontSize: 13, color: Colors.white70),
                      ),
                      const SizedBox(height: 14),
                      if (filtered.isEmpty)
                        const _EmptyState()
                      else
                        ...filtered.map(
                          (c) => _SuggestionCard(
                            complaint: c,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ComplaintDetailPage(complaint: c),
                                ),
                              );
                            },
                          ),
                        ),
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
}

// ─── Header ──────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.transparent,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button removed for Bottom Navigation
              const SizedBox(height: 12),
              const Text(
                'Monitor Suggestions',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'View all student suggestions and admin activity',
                style: TextStyle(color: Color(0xFFFFCDD2), fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Stats Row ────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final int total, pending, reviewed, resolved;
  const _StatsRow({
    required this.total,
    required this.pending,
    required this.reviewed,
    required this.resolved,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Adjust aspect ratio based on width to prevent overflow
        final double cardRatio = constraints.maxWidth < 360 ? 1.5 : 1.8;
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: cardRatio,
          children: [
            _StatCard(
              icon: Icons.chat_bubble_rounded,
              iconBg: const Color(0xFFDC2626),
              count: total,
              label: 'Total',
            ),
            _StatCard(
              icon: Icons.access_time_rounded,
              iconBg: const Color(0xFFF59E0B),
              count: pending,
              label: 'Pending',
            ),
            _StatCard(
              icon: Icons.remove_red_eye_rounded,
              iconBg: const Color(0xFF3B82F6),
              count: reviewed,
              label: 'Reviewed',
            ),
            _StatCard(
              icon: Icons.check_circle_rounded,
              iconBg: const Color(0xFF22C55E),
              count: resolved,
              label: 'Resolved',
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final int count;
  final String label;
  const _StatCard({
    required this.icon,
    required this.iconBg,
    required this.count,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconBg, size: 20),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$count',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

// ─── Search Bar ───────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.18),
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: const InputDecoration(
          hintText: 'Search suggestions...',
          prefixIcon: Icon(
            Icons.search_rounded,
            color: Color(0xFF9CA3AF),
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

// ─── Status Filter ────────────────────────────────────────────────────────────

class _StatusFilterButton extends StatelessWidget {
  final String selected;
  final List<String> options;
  final ValueChanged<String> onChanged;
  const _StatusFilterButton({
    required this.selected,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final res = await showModalBottomSheet<String>(
          context: context,
          builder: (_) => _StatusSheet(options: options, selected: selected),
        );
        if (res != null) onChanged(res);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.18),
              blurRadius: 15,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.filter_list_rounded,
              size: 18,
              color: Color(0xFF6B7280),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(selected, style: const TextStyle(fontSize: 14)),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF9CA3AF),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusSheet extends StatelessWidget {
  final List<String> options;
  final String selected;
  const _StatusSheet({required this.options, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: options
          .map(
            (o) => ListTile(
              title: Text(o),
              trailing: o == selected
                  ? const Icon(Icons.check, color: Colors.red)
                  : null,
              onTap: () => Navigator.pop(context, o),
            ),
          )
          .toList(),
    );
  }
}

// ─── Category Dropdown ────────────────────────────────────────────────────────

class _CategoryDropdown extends StatelessWidget {
  final String selected;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  const _CategoryDropdown({
    required this.selected,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.18),
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected,
          isExpanded: true,
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ─── Suggestion Card ──────────────────────────────────────────────────────────

class _SuggestionCard extends StatelessWidget {
  final Complaint complaint;
  final VoidCallback onTap;
  const _SuggestionCard({required this.complaint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = complaint;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    s.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                _StatusBadge(status: s.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'By ${s.name.isNotEmpty ? s.name : "Anonymous"} • ${DateFormat('MMM d, y').format(s.createdAt.toDate())}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
            ),
            const SizedBox(height: 8),
            Text(
              s.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _statusBg(status),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: _statusColor(status),
        ),
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Text(
          'No suggestions found',
          style: TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}
