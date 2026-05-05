import 'package:flutter/material.dart';
import '../../controllers/complaint_controller.dart';
import '../../models/complaint_model.dart';
import '../../utils/app_routes.dart';

class ReviewedPage extends StatefulWidget {
  const ReviewedPage({super.key});

  @override
  State<ReviewedPage> createState() => _ReviewedPageState();
}

class _ReviewedPageState extends State<ReviewedPage> {
  final ComplaintController _controller = ComplaintController();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Complaint>>(
      stream: _controller.streamAllComplaints(status: 'Reviewed'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final complaints = snapshot.data ?? [];

        if (complaints.isEmpty) {
          return const Center(child: Text('No reviewed complaints'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: complaints.length,
          itemBuilder: (context, index) {
            final complaint = complaints[index];
            return GestureDetector(
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.complaintDetail,
                arguments: complaint,
              ),
              child: _complaintTile(complaint, context),
            );
          },
        );
      },
    );
  }

  Widget _complaintTile(Complaint complaint, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        title: Text(
          complaint.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('By: ${complaint.name} • ${complaint.category}'),
            const SizedBox(height: 8),
            Text(
              complaint.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        onTap: null,
      ),
    );
  }
}
