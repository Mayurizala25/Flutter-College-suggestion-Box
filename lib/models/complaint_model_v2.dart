import 'package:cloud_firestore/cloud_firestore.dart';

class Complaint {
  final String id;
  final String userId;
  final String name;
  final String title;
  final String description;
  final String phone;
  final String category; // Student, Teacher, Facility, Other
  final String status; // Pending, Reviewed, Resolved, Rejected
  final String adminReply;
  final Timestamp createdAt;

  Complaint({
    required this.id,
    required this.userId,
    required this.name,
    required this.title,
    required this.description,
    required this.phone,
    required this.category,
    required this.status,
    required this.adminReply,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'name': name,
    'title': title,
    'description': description,
    'phone': phone,
    'category': category,
    'status': status,
    'adminReply': adminReply,
    'createdAt': createdAt,
  };

  factory Complaint.fromMap(Map<String, dynamic> data, {String id = ''}) {
    return Complaint(
      id: id,
      userId: data['userId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      category: data['category'] as String? ?? 'Other',
      status: data['status'] as String? ?? 'Pending',
      adminReply: data['adminReply'] as String? ?? '',
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  factory Complaint.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Complaint.fromMap(doc.data() ?? {}, id: doc.id);
  }

  @override
  String toString() =>
      'Complaint(id: $id, title: $title, status: $status, category: $category)';
}
