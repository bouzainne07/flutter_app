import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_app/screens/employee/profile_screen.dart';
import 'package:flutter_app/screens/employee/calendar_screen.dart';
import 'package:flutter_app/screens/employee/request_leave_screen.dart';
import 'package:printing/printing.dart';
import 'employee_profile_screen.dart';
import 'my_leaves_screen.dart';
import '../../services/pdf_service.dart';
class EmployeeHomeScreen extends StatelessWidget {
  const EmployeeHomeScreen({super.key});

  Future<Map<String, dynamic>?> getUserData() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) return null;

    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    return doc.data() as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: getUserData(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final userData = snapshot.data!;

        String fullName = userData['fullName'] ?? '';
        String department = userData['department'] ?? '';
        String email = userData['email'] ?? '';
        String phone = userData['phone'] ?? '';
        String? photo = userData['photoUrl'];

        return Scaffold(
          backgroundColor: Colors.grey[50],

          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.deepPurple,
            title: const Text(
              "Espace Employé",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 24,
                color: Colors.deepPurple,
              ),
            ),
            centerTitle: true,
          ),

          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  /// Carte Bienvenue
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.deepPurple, Colors.purpleAccent],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(20),

                      child: Row(
                        children: [

                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white,

                            backgroundImage:
                            photo != null
                                ? NetworkImage(photo)
                                : null,

                            child: photo == null
                                ? const Icon(
                              Icons.person,
                              color: Colors.deepPurple,
                              size: 40,
                            )
                                : null,
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                const Text(
                                  "Bienvenue",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white70,
                                  ),
                                ),

                                Text(
                                  fullName,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  department,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),

                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// Informations
                  const Text(
                    "Informations",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),

                    child: Column(
                      children: [

                        ListTile(
                          leading: const Icon(Icons.email),
                          title: Text(email),
                        ),

                        ListTile(
                          leading: const Icon(Icons.phone),
                          title: Text(phone),
                        ),

                        ListTile(
                          leading: const Icon(Icons.business),
                          title: Text(department),
                        ),

                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// Actions rapides
                  const Text(
                    "Actions rapides",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 15,

                    children: [

                      _buildActionCard(
                        "Télécharger PDF",
                        Icons.picture_as_pdf,
                        Colors.red,
                            () async {

                          final pdf = await PdfService.generateEmployeePdf(
                            name: fullName,
                            email: email,
                            phone: phone,
                            department: department,
                          );

                          await Printing.layoutPdf(
                            onLayout: (format) async => pdf!.save(),
                          );

                        },
                      ),

                      _buildActionCard(
                        "Demander congé",
                        Icons.calendar_today,
                        Colors.deepPurple,
                            () {

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RequestLeaveScreen(),
                            ),
                          );

                        },
                      ),

                      _buildActionCard(
                        "Mes congés",
                        Icons.list_alt,
                        Colors.orange,
                            () {

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MyLeavesScreen(),
                            ),
                          );

                        },
                      ),

                      _buildActionCard(
                        "Calendrier",
                        Icons.calendar_month,
                        Colors.teal,
                            () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CalendarScreen(),
                            ),
                          );
                        },
                      ),

              _buildActionCard(
                "Profil",
                Icons.person_outline,
                Colors.pink,
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EmployeeProfileScreen(),
                    ),
                  );
                },
              ),

                    ],
                  ),

                ],
              ),
            ),
          ),
        );
      },
    );
  }




  Widget _buildActionCard(
      String title,
      IconData icon,
      Color color,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Icon(icon, color: color, size: 30),

            const SizedBox(height: 10),

            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),

          ],
        ),
      ),
    );
  }
}