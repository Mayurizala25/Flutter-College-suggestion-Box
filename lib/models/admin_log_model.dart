import 'package:cloud_firestore/cloud_firestore.dart';

class AdminLog {
  final String id;
  final String adminId;
  final String adminName;
  final String action; // 'status_update' | 'reply_added' | 'delete'
  final String complaintId;
  final String complaintTitle;
  final Timestamp timestamp;

  AdminLog({
    required this.id,
    required this.adminId,
    required this.adminName,
    required this.action,
    required this.complaintId,
    required this.complaintTitle,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'adminId': adminId,
    'adminName': adminName,
    'action': action,
    'complaintId': complaintId,
    'complaintTitle': complaintTitle,
    'timestamp': timestamp,
  };

  factory AdminLog.fromMap(Map<String, dynamic> data, {String id = ''}) {
    return AdminLog(
      id: id,
      adminId: data['adminId'] as String? ?? '',
      adminName: data['adminName'] as String? ?? 'Unknown Admin',
      action: data['action'] as String? ?? '',
      complaintId: data['complaintId'] as String? ?? '',
      complaintTitle: data['complaintTitle'] as String? ?? 'Unknown Title',
      timestamp: data['timestamp'] is Timestamp ? data['timestamp'] : Timestamp.now(),
    );
  }

  factory AdminLog.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return AdminLog.fromMap(doc.data() ?? {}, id: doc.id);
  }
}
