import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'stat_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/screens/admin/employees_list_screen.dart';
import 'package:flutter_app/screens/admin/leaves_list_screen.dart';
class StatsGrid extends StatelessWidget {
  const StatsGrid({super.key});

  Future<Map<String, int>> getStats() async {

    // total employés
    var employees = await FirebaseFirestore.instance
        .collection("users")
        .where("role", isEqualTo: "employee")
        .get();

    // congés en attente
    var pending = await FirebaseFirestore.instance
        .collection("leave_requests")
        .where("status", isEqualTo: "pending")
        .get();

    // congés approuvés
    var approved = await FirebaseFirestore.instance
        .collection("leave_requests")
        .where("status", isEqualTo: "approved")
        .get();

    // congés refusés
    var rejected = await FirebaseFirestore.instance
        .collection("leave_requests")
        .where("status", isEqualTo: "rejected")
        .get();

    return {
      "employees": employees.docs.length,
      "pending": pending.docs.length,
      "approved": approved.docs.length,
      "rejected": rejected.docs.length,
    };
  }

  @override
  Widget build(BuildContext context) {

    return FutureBuilder(
      future: getStats(),

      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final stats = snapshot.data!;

        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.5,

          children: [

            StatCard(
              title: "Total employés",
              value: stats["employees"].toString(),
              icon: Icons.people,
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EmployeesListScreen(),
                  ),
                );
              },
            ),

            StatCard(
              title: "Congés en attente",
              value: stats["pending"].toString(),
              icon: Icons.access_time,
              color: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LeavesListScreen(status: "pending"),
                  ),
                );
              },
            ),

            StatCard(
              title: "Congés approuvés",
              value: stats["approved"].toString(),
              icon: Icons.check_circle,
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LeavesListScreen(status: "approved"),
                  ),
                );
              },
            ),

            StatCard(
              title: "Congés refusés",
              value: stats["rejected"].toString(),
              icon: Icons.cancel,
              color: Colors.red,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LeavesListScreen(status: "rejected"),
                  ),
                );
              },
            ),

          ],
        );
      },
    );
  }
}