import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaveRequestsList extends StatefulWidget {
  const LeaveRequestsList({super.key});

  @override
  State<LeaveRequestsList> createState() => _LeaveRequestsListState();
}

class _LeaveRequestsListState extends State<LeaveRequestsList> {
  bool _isProcessing = false;
  String? _processingId;

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  int _getNumberOfDays(String startDate, String endDate) {
    try {
      final start = DateTime.parse(startDate);
      final end = DateTime.parse(endDate);
      return end.difference(start).inDays + 1;
    } catch (e) {
      return 0;
    }
  }

  Color _getLeaveTypeColor(String? leaveType) {
    switch (leaveType) {
      case 'Congés payés':
        return Colors.blue;
      case 'Congé maladie':
        return Colors.red;
      case 'Congé sans solde':
        return Colors.orange;
      case 'RTT':
        return Colors.teal;
      default:
        return Colors.deepPurple;
    }
  }

  IconData _getLeaveTypeIcon(String? leaveType) {
    switch (leaveType) {
      case 'Congés payés':
        return Icons.beach_access;
      case 'Congé maladie':
        return Icons.medical_services;
      case 'Congé sans solde':
        return Icons.money_off;
      case 'RTT':
        return Icons.access_time;
      default:
        return Icons.calendar_today;
    }
  }

  Future<void> _updateLeaveStatus(
      String docId,
      String newStatus,
      String employeeName,
      String employeeId,
      ) async {
    setState(() {
      _isProcessing = true;
      _processingId = docId;
    });

    try {
      // Mettre à jour le statut de la demande
      await FirebaseFirestore.instance
          .collection("leave_requests")
          .doc(docId)
          .update({
        "status": newStatus,
        "processedAt": Timestamp.now(),
        "processedBy": FirebaseAuth.instance.currentUser?.uid,
      });

      // Créer une notification pour l'employé
      await FirebaseFirestore.instance.collection("notifications").add({
        "userId": employeeId,
        "title": "Demande de congé ${newStatus == 'approved' ? 'approuvée' : 'refusée'}",
        "message": "Votre demande de congé a été ${newStatus == 'approved' ? 'approuvée' : 'refusée'}",
        "type": "leave_request",
        "requestId": docId,
        "isRead": false,
        "createdAt": Timestamp.now(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Demande de ${employeeName} ${newStatus == 'approved' ? 'approuvée' : 'refusée'}",
            ),
            backgroundColor: newStatus == 'approved' ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur: $e"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _processingId = null;
        });
      }
    }
  }

  void _showConfirmationDialog(
      BuildContext context,
      String docId,
      String employeeName,
      String employeeId,
      String newStatus,
      ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Icon(
            newStatus == 'approved' ? Icons.check_circle : Icons.cancel,
            color: newStatus == 'approved' ? Colors.green : Colors.red,
            size: 50,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                newStatus == 'approved'
                    ? "Approuver la demande"
                    : "Refuser la demande",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Voulez-vous ${newStatus == 'approved' ? 'approuver' : 'refuser'} la demande de congé de $employeeName ?",
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Annuler"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _updateLeaveStatus(docId, newStatus, employeeName, employeeId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: newStatus == 'approved' ? Colors.green : Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(newStatus == 'approved' ? "Approuver" : "Refuser"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.beach_access,
                    color: Colors.deepPurple,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Demandes de congé en attente",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Gérez les demandes des employés",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge de compteur
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("leave_requests")
                      .where("status", isEqualTo: "pending")
                      .snapshots(),
                  builder: (context, snapshot) {
                    int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "$count en attente",
                        style: const TextStyle(
                          color: Colors.deepPurple,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Liste des demandes
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("leave_requests")
                .where("status", isEqualTo: "pending")
                .orderBy("createdAt", descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 40,
                          color: Colors.red[300],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Erreur de chargement",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Colors.deepPurple,
                    ),
                  ),
                );
              }

              final requests = snapshot.data!.docs;

              if (requests.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(30),
                  child: Center(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_outline,
                            size: 40,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Aucune demande en attente",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Toutes les demandes ont été traitées",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: requests.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final doc = requests[index];
                  final data = doc.data() as Map<String, dynamic>;
                  final id = doc.id;

                  String employeeName = data["employeeName"] ?? "Inconnu";
                  String employeeId = data["employeeId"] ?? "";
                  String startDate = data["startDate"] ?? "";
                  String endDate = data["endDate"] ?? "";
                  String leaveType = data["leaveType"] ?? "Congé";
                  String reason = data["reason"] ?? "";
                  String department = data["department"] ?? "";

                  int numberOfDays = _getNumberOfDays(startDate, endDate);
                  bool isLoading = _isProcessing && _processingId == id;

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.grey[200]!,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // En-tête avec avatar et infos
                          Row(
                            children: [
                              // Avatar avec initiales
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: _getLeaveTypeColor(leaveType).withOpacity(0.2),
                                child: Text(
                                  employeeName.isNotEmpty ? employeeName[0].toUpperCase() : "?",
                                  style: TextStyle(
                                    color: _getLeaveTypeColor(leaveType),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Infos employé
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      employeeName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          _getLeaveTypeIcon(leaveType),
                                          size: 12,
                                          color: _getLeaveTypeColor(leaveType),
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            leaveType,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (department.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        department,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[500],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              // Badge durée
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.deepPurple.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "$numberOfDays j",
                                  style: const TextStyle(
                                    color: Colors.deepPurple,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Période
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.grey[200]!,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: Colors.deepPurple,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "${_formatDate(startDate)} - ${_formatDate(endDate)}",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Raison (si disponible)
                          if (reason.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey[200]!,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.comment_outlined,
                                    size: 14,
                                    color: Colors.deepPurple,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      reason,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[700],
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 12),

                          // Boutons d'action
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: isLoading
                                      ? null
                                      : () {
                                    _showConfirmationDialog(
                                      context,
                                      id,
                                      employeeName,
                                      employeeId,
                                      'approved',
                                    );
                                  },
                                  icon: isLoading && _processingId == id
                                      ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                      : const Icon(Icons.check, size: 18),
                                  label: Text(
                                    isLoading && _processingId == id
                                        ? "Traitement..."
                                        : "Approuver",
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: isLoading
                                      ? null
                                      : () {
                                    _showConfirmationDialog(
                                      context,
                                      id,
                                      employeeName,
                                      employeeId,
                                      'rejected',
                                    );
                                  },
                                  icon: const Icon(Icons.close, size: 18),
                                  label: const Text("Refuser"),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}