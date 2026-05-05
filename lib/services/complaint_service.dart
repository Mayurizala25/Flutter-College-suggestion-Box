import '../models/complaint_model.dart';
import 'firestore_service.dart';

class ComplaintService {
  final FirestoreService _service = FirestoreService();

  Future<void> createComplaint({
    required String userId,
    required String name,
    required String title,
    required String description,
    required String phone,
    required String category,
  }) async {
    await _service.createComplaint(
      userId: userId,
      name: name,
      title: title,
      description: description,
      phone: phone,
      category: category,
    );
  }

  Stream<List<Complaint>> complaintsStream({
    String? status,
    String? category,
    int limit = 50,
  }) => _service.streamComplaints(status: status, category: category).map((
    complaints,
  ) {
    if (limit > 0 && complaints.length > limit) {
      return complaints.sublist(0, limit);
    }

    return complaints;
  });
}
