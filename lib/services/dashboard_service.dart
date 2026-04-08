import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_app/screens/dashboard/dashboard_screen.dart';

class DashboardService {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// total employés
  Future<int> getTotalEmployees() async {

    final snapshot = await _firestore.collection('users').get();

    return snapshot.docs.length;
  }

  /// congés en attente
  Future<int> getPendingLeaves() async {

    final snapshot = await _firestore
        .collection('leave_requests')
        .where('status', isEqualTo: 'pending')
        .get();

    return snapshot.docs.length;
  }

  /// congés approuvés
  Future<int> getApprovedLeaves() async {

    final snapshot = await _firestore
        .collection('leave_requests')
        .where('status', isEqualTo: 'approved')
        .get();

    return snapshot.docs.length;
  }

  /// congés refusés
  Future<int> getRejectedLeaves() async {

    final snapshot = await _firestore
        .collection('leave_requests')
        .where('status', isEqualTo: 'rejected')
        .get();

    return snapshot.docs.length;
  }

}