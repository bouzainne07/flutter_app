import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<Map<String, int>> streamLeaveStats() {
    return FirebaseFirestore.instance
        .collection('leave_requests')
        .snapshots()
        .map((snapshot) {
      Map<String, int> stats = {
        "approved": 0,
        "refused": 0,
        "pending": 0,
      };

      for (var doc in snapshot.docs) {
        String status = doc['status'].toString().toLowerCase();

        if (status == 'approved') {
          stats['approved'] = stats['approved']! + 1;
        } else if (status == 'rejected') {
          stats['refused'] = stats['refused']! + 1; // 🔥 mapping ici
        } else if (status == 'pending') {
          stats['pending'] = stats['pending']! + 1;
        }
      }

      return stats;
    });
  }}