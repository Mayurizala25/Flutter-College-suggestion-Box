import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/complaint_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _complaintsRef =>
      _firestore.collection('complaints');

  /// Create a new complaint
  Future<String> createComplaint({
    required String userId,
    required String name,
    required String title,
    required String description,
    required String phone,
    required String category,
  }) async {
    final docRef = _complaintsRef.doc();
    await docRef.set({
      'id': docRef.id,
      'userId': userId,
      'name': name,
      'title': title,
      'description': description,
      'phone': phone,
      'category': category,
      'status': 'Pending',
      'adminReply': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  /// Stream all complaints (filters at Firestore level)
  Stream<List<Complaint>> streamComplaints({String? status, String? category}) {
    Query<Map<String, dynamic>> query = _complaintsRef.orderBy(
      'createdAt',
      descending: true,
    );

    final useStatusFilter = status != null && status != 'All' && status.isNotEmpty;
    final useCategoryFilter = category != null && category != 'All' && category.isNotEmpty;

    if (useStatusFilter) {
      query = query.where('status', isEqualTo: status);
    }
    if (useCategoryFilter) {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Complaint.fromDoc(doc)).toList();
    });
  }

  /// Stream specific user's complaints
  Stream<List<Complaint>> streamUserComplaints({
    required String userId,
    String? status,
    String? category,
  }) {
    Query<Map<String, dynamic>> query = _complaintsRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true);

    final useStatusFilter = status != null && status != 'All' && status.isNotEmpty;
    final useCategoryFilter = category != null && category != 'All' && category.isNotEmpty;

    if (useStatusFilter) {
      query = query.where('status', isEqualTo: status);
    }
    if (useCategoryFilter) {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Complaint.fromDoc(doc)).toList();
    });
  }

  /// Update complaint status
  Future<void> updateComplaintStatus({
    required String complaintId,
    required String status,
  }) async {
    await _complaintsRef.doc(complaintId).update({'status': status});
  }

  /// Update admin reply
  Future<void> updateAdminReply({
    required String complaintId,
    required String reply,
  }) async {
    await _complaintsRef.doc(complaintId).update({'adminReply': reply});
  }

  /// Delete a complaint by ID
  Future<void> deleteComplaint({required String complaintId}) async {
    await _complaintsRef.doc(complaintId).delete();
  }

  /// Get single complaint by ID
  Future<Complaint?> getComplaint(String complaintId) async {
    final doc = await _complaintsRef.doc(complaintId).get();
    if (doc.exists) {
      return Complaint.fromDoc(doc);
    }
    return null;
  }

  /// Get count of complaints by status
  Future<Map<String, int>> getComplaintCounts() async {
    try {
      final pending = await _complaintsRef
          .where('status', isEqualTo: 'Pending')
          .count()
          .get();

      final reviewed = await _complaintsRef
          .where('status', isEqualTo: 'Reviewed')
          .count()
          .get();

      final resolved = await _complaintsRef
          .where('status', isEqualTo: 'Resolved')
          .count()
          .get();

      final rejected = await _complaintsRef
          .where('status', isEqualTo: 'Rejected')
          .count()
          .get();

      return {
        'Pending': pending.count ?? 0,
        'Reviewed': reviewed.count ?? 0,
        'Resolved': resolved.count ?? 0,
        'Rejected': rejected.count ?? 0,
      };
    } catch (e) {
      print('Error getting counts: $e');
      return {'Pending': 0, 'Reviewed': 0, 'Resolved': 0, 'Rejected': 0};
    }
  }
}
