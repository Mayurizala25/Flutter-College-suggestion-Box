import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/complaint_model.dart';
import '../models/admin_log_model.dart';
import '../screen/user/auth_service.dart' show AppSession;

class ComplaintController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _complaintsRef =>
      _firestore.collection('complaints');

  CollectionReference<Map<String, dynamic>> get _adminLogsRef =>
      _firestore.collection('adminLogs');

  /// Create a new complaint
  Future<String> createComplaint({
    required String userId,
    required String name,
    required String title,
    required String description,
    required String phone,
    required String category,
  }) async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in!");

    final actualUserId = user.uid; // Force using the actual logged-in user's ID

    final docRef = _complaintsRef.doc();
    final newComplaint = Complaint(
      id: docRef.id,
      userId: actualUserId,
      name: name,
      title: title,
      description: description,
      phone: phone,
      category: category,
      status: 'Pending',
      adminReply: '',
      createdAt: Timestamp.now(),
    );

    await docRef.set(newComplaint.toMap());
    return docRef.id;
  }

  /// Get all complaints (admin view) - filters at Firestore level
  Stream<List<Complaint>> streamAllComplaints({
    String? status,
    String? category,
  }) {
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

  /// Get user's own complaints - filters at Firestore level
  Stream<List<Complaint>> streamUserComplaints({
    required String userId,
    String? status,
    String? category,
  }) {
    final User? user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    final actualUserId = user.uid; // Force using logged-in user's ID

    Query<Map<String, dynamic>> query = _complaintsRef
        .where('userId', isEqualTo: actualUserId)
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

  /// Update complaint status (admin only)
  Future<void> updateStatus({
    required String complaintId,
    required String newStatus,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in!");

    await _complaintsRef.doc(complaintId).update({
      'status': newStatus,
      'updatedBy': user.uid,
    });
    
    final complaint = await getComplaint(complaintId);
    if (complaint != null) {
      await _logAction(
        action: 'status_update',
        complaintId: complaintId,
        complaintTitle: complaint.title,
      );
    }
  }

  /// Add admin reply (admin only)
  Future<void> addAdminReply({
    required String complaintId,
    required String reply,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in!");

    await _complaintsRef.doc(complaintId).update({
      'adminReply': reply,
      'updatedBy': user.uid,
    });
    
    final complaint = await getComplaint(complaintId);
    if (complaint != null) {
      await _logAction(
        action: 'reply_added',
        complaintId: complaintId,
        complaintTitle: complaint.title,
      );
    }
  }

  /// Delete complaint (admin only)
  Future<void> deleteComplaint({required String complaintId}) async {
    final complaint = await getComplaint(complaintId);
    if (complaint != null) {
      await _logAction(
        action: 'delete',
        complaintId: complaintId,
        complaintTitle: complaint.title,
      );
    }
    await _complaintsRef.doc(complaintId).delete();
  }

  Future<void> _logAction({
    required String action,
    required String complaintId,
    required String complaintTitle,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    final adminName = AppSession.current?.name ?? 'Admin';
    final docRef = _adminLogsRef.doc();
    final log = AdminLog(
      id: docRef.id,
      adminId: user.uid,
      adminName: adminName,
      action: action,
      complaintId: complaintId,
      complaintTitle: complaintTitle,
      timestamp: Timestamp.now(),
    );
    await docRef.set(log.toMap());
  }

  Stream<List<AdminLog>> streamAdminLogs() {
    return _adminLogsRef
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => AdminLog.fromDoc(doc)).toList());
  }

  /// Get single complaint
  Future<Complaint?> getComplaint(String complaintId) async {
    final doc = await _complaintsRef.doc(complaintId).get();
    if (doc.exists) {
      return Complaint.fromDoc(doc);
    }
    return null;
  }

  /// Get complaint counts by status
  Future<Map<String, int>> getCounts() async {
    try {
      final pending = await _complaintsRef.where('status', isEqualTo: 'Pending').count().get();
      final reviewed = await _complaintsRef.where('status', isEqualTo: 'Reviewed').count().get();
      final resolved = await _complaintsRef.where('status', isEqualTo: 'Resolved').count().get();
      final rejected = await _complaintsRef.where('status', isEqualTo: 'Rejected').count().get();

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

  Future<Map<String, int>> getUserStats() async {
    try {
      final total = await _firestore.collection('users').count().get();
      final students = await _firestore.collection('users').where('role', isEqualTo: 'student').count().get();
      final admins = await _firestore.collection('users').where('role', isEqualTo: 'admin').count().get();
      
      return {
        'Total': total.count ?? 0,
        'Students': students.count ?? 0,
        'Admins': admins.count ?? 0,
      };
    } catch (e) {
      print('Error getting user stats: $e');
      return {'Total': 0, 'Students': 0, 'Admins': 0};
    }
  }

  // ── USER MANAGEMENT (Super Admin Only) ─────────────────────────────────────

  Stream<List<Map<String, dynamic>>> streamAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Not authenticated");

    await _firestore.collection('users').doc(uid).update({
      'role': newRole,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _logAction(
      action: 'role_update',
      complaintId: uid, // using complaintId field to store target user id
      complaintTitle: 'Changed user role to $newRole',
    );
  }

  Future<void> deleteUser(String uid) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Not authenticated");
    
    // Note: We can delete the user's Firestore document.
    // Deleting the actual Firebase Auth record requires Admin SDK or the user themselves.
    // Here we remove their database profile so they can't access the system.
    await _firestore.collection('users').doc(uid).delete();

    await _logAction(
      action: 'user_deleted',
      complaintId: uid,
      complaintTitle: 'Deleted user profile',
    );
  }
}
