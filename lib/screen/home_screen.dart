import 'package:flutter/material.dart';
import 'user/auth_service.dart';
import '../controllers/complaint_controller.dart';
import '../models/complaint_model.dart';
import '../utils/app_routes.dart';
import '../widgets/app_background.dart';

class HomeScreen extends StatefulWidget {
  final UserSession? session;

  const HomeScreen({super.key, this.session});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _phone = TextEditingController();

  final ComplaintController _controller = ComplaintController();

  String _category = 'Student';
  bool _loading = false;

  final List<String> categories = [
    'Student',
    'Teacher',
    'Administration',
    'Security',
    'Maintenance',
    'Cleaning Staff',
    'Plumber',
    'Electrician',
    'Lab Staff',
    'Library',
    'Canteen',
    'Transport',
    'Hostel',
    'IT Support',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _name.text =
        widget.session?.name ?? AuthService().currentUser?.displayName ?? '';
  }

  /// 🔥 SUBMIT
  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final uid = AuthService().currentUser?.uid ?? 'guest';

      await _controller.createComplaint(
        userId: uid,
        name: _name.text.trim(),
        title: _title.text.trim(),
        description: _desc.text.trim(),
        phone: _phone.text.trim(),
        category: _category,
      );

      _title.clear();
      _desc.clear();
      _phone.clear();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Complaint submitted")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => _loading = false);
  }

  /// 🔥 LOGOUT
  Future<void> logout() async {
    await AuthService().signOut();
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  /// 🔥 STATUS COLOR
  Color statusColor(String s) {
    switch (s) {
      case "Resolved":
        return Colors.green;
      case "Rejected":
        return Colors.red;
      case "Reviewed":
        return Colors.blue;
      default:
        return Colors.orange; // Pending
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Campus Voice",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),

      body: AppBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// 🔥 WELCOME CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xffB71C1C), Color(0xffE53935)],
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  "Welcome, ${widget.session?.name ?? "User"}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// 🔥 COMPLAINT FORM
              Container(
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
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _field(_name, "Name"),
                        _field(_title, "Title"),
                        _field(_desc, "Description", max: 3),
                        _field(_phone, "Phone", type: TextInputType.phone),

                        const SizedBox(height: 10),

                        DropdownButtonFormField<String>(
                          value: _category,
                          isExpanded: true,
                          icon: const Icon(Icons.expand_more_rounded),
                          dropdownColor: Colors.white,
                          items: categories
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    e,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => _category = v);
                          },
                          decoration: InputDecoration(
                            labelText: "Category",
                            prefixIcon: const Icon(Icons.category_outlined),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(16),
                              ),
                              borderSide: BorderSide(
                                color: Color(0xFFB71C1C),
                                width: 1.4,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 16,
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        ElevatedButton(
                          onPressed: _loading ? null : submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF9E0000),
                            minimumSize: const Size(double.infinity, 50),
                            shape: const StadiumBorder(),
                            elevation: 8,
                            shadowColor: Colors.black45,
                          ),
                          child: _loading
                              ? const CircularProgressIndicator(
                                  color: Color(0xFF9E0000),
                                )
                              : const Text(
                                  "Submit",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// 🔥 TITLE
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "My Complaints",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              /// 🔥 USER-WISE LIST
              StreamBuilder<List<Complaint>>(
                stream: user == null
                    ? null
                    : _controller.streamUserComplaints(userId: user.uid),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snap.hasData || snap.data!.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text("No complaints yet"),
                    );
                  }

                  final list = snap.data!;

                  return ListView.builder(
                    itemCount: list.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (c, i) {
                      final item = list[i];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.1),
                              blurRadius: 15,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),

                          /// 🔥 DESCRIPTION + ADMIN REPLY
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),

                              if (item.adminReply.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Text(
                                  "Admin: ${item.adminReply}",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ],
                          ),

                          /// 🔥 STATUS BADGE
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor(item.status).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              item.status,
                              style: TextStyle(
                                color: statusColor(item.status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔥 INPUT FIELD
  Widget _field(
    TextEditingController c,
    String label, {
    int max = 1,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: c,
        maxLines: max,
        keyboardType: type,
        validator: (v) => (v == null || v.isEmpty) ? "Enter $label" : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
