import 'package:flutter/material.dart';
import 'widgets/hello_card.dart';
import 'widgets/stats_grid.dart';
import 'widgets/absence_chart.dart';
import 'widgets/leave_requests_list.dart';
import '../admin/manage_users_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDCE8F8),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                "Mon SIRH Mobile",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              const HelloCard(),

              const SizedBox(height: 20),

              const StatsGrid(),

              const SizedBox(height: 20),

              AbsenceChart(),

              const SizedBox(height: 20),

              const LeaveRequestsList(),

              const SizedBox(height: 20),

              // ✅ bouton utilisateurs
              _buildCard(
                context,
                "Utilisateurs",
                Icons.people,
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageUsersScreen(),
                    ),
                  );
                },
              ),

            ],
          ),
        ),
      ),
    );
  }

  // ✅ fonction card
  Widget _buildCard(
      BuildContext context,
      String title,
      IconData icon,
      VoidCallback onTap,
      ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}