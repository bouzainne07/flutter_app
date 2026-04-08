import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../services/leave_service.dart';

class AbsenceChart extends StatelessWidget {
  const AbsenceChart({super.key});

  @override
  Widget build(BuildContext context) {
    final service = LeaveService();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDarkMode
              ? [Colors.grey[900]!, Colors.grey[850]!]
              : [Colors.white, Colors.grey[50]!],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec icône et titre
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_today,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                "Absences des employés",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Graphique circulaire
          SizedBox(
            height: 220,
            child: StreamBuilder<Map<String, int>>(
              stream: service.streamLeaveStats(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.grey[400],
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Erreur de chargement",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: Text("Aucune donnée disponible"),
                  );
                }

                final data = snapshot.data!;
                final approved = data['approved']?.toDouble() ?? 0;
                final refused = data['refused']?.toDouble() ?? 0;
                final pending = data['pending']?.toDouble() ?? 0;
                final total = approved + refused + pending;

                // Si pas de données, afficher un message
                if (total == 0) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.grey[400],
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Aucune absence enregistrée",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        centerSpaceRadius: 50,
                        sectionsSpace: 3,
                        startDegreeOffset: -90,
                        sections: [
                          PieChartSectionData(
                            value: approved,
                            color: const Color(0xFF4CAF50),
                            title: approved > 0 ? "${((approved / total) * 100).toStringAsFixed(0)}%" : "",
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            radius: 60,
                            showTitle: approved > 0,
                          ),
                          PieChartSectionData(
                            value: refused,
                            color: const Color(0xFFF44336),
                            title: refused > 0 ? "${((refused / total) * 100).toStringAsFixed(0)}%" : "",
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            radius: 60,
                            showTitle: refused > 0,
                          ),
                          PieChartSectionData(
                            value: pending,
                            color: const Color(0xFFFF9800),
                            title: pending > 0 ? "${((pending / total) * 100).toStringAsFixed(0)}%" : "",
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            radius: 60,
                            showTitle: pending > 0,
                          ),
                        ],
                        borderData: FlBorderData(show: false),
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {},
                          enabled: true,
                        ),
                      ),
                    ),
                    // Centre du graphique avec le total
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey[800] : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            total.toString(),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "Total",
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // Légende interactive - CORRECTION ICI
          Builder(
            builder: (context) {
              // Créer un nouveau StreamBuilder pour la légende
              return StreamBuilder<Map<String, int>>(
                stream: service.streamLeaveStats(),
                builder: (context, legendSnapshot) {
                  if (!legendSnapshot.hasData) {
                    return const SizedBox.shrink();
                  }

                  final legendData = legendSnapshot.data!;

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey[850] : Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildLegendItem(
                          context,
                          label: "Approuvées",
                          count: legendData['approved'] ?? 0,
                          color: const Color(0xFF4CAF50),
                        ),
                        _buildLegendItem(
                          context,
                          label: "Refusées",
                          count: legendData['refused'] ?? 0,
                          color: const Color(0xFFF44336),
                        ),
                        _buildLegendItem(
                          context,
                          label: "En attente",
                          count: legendData['pending'] ?? 0,
                          color: const Color(0xFFFF9800),
                        ),
                      ],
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

  Widget _buildLegendItem(
      BuildContext context, {
        required String label,
        required int count,
        required Color color,
      }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.grey[900],
          ),
        ),
      ],
    );
  }
}