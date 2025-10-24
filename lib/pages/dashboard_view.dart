import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devfest_poll_app/service/firestore_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = context.read<FirestoreService>();

    return Scaffold(
      appBar: AppBar(title: const Text("Resultados en Vivo - DevFest")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: firestoreService.pollStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data?.data() == null) {
            return const Center(
              child: Text("Esperando datos de la encuesta..."),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final options = data['options'] is Map
              ? data['options'] as Map<String, dynamic>
              : <String, dynamic>{};

          final javaVotes = (options['java'] ?? 0).toDouble();
          final nodeVotes = (options['node'] ?? 0).toDouble();
          final pythonVotes = (options['python'] ?? 0).toDouble();
          final otherVotes = (options['other'] ?? 0).toDouble();

          final totalVotes = javaVotes + nodeVotes + pythonVotes + otherVotes;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  data['question_title'] ?? 'Resultados',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  "Total de Votos: ${totalVotes.toInt()}",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 50),
                Expanded(
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: totalVotes > 0 ? totalVotes * 1.2 : 1,
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (double value, TitleMeta meta) {
                              const style = TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              );
                              String text;
                              switch (value.toInt()) {
                                case 0:
                                  text = 'Java';
                                  break;
                                case 1:
                                  text = 'Node';
                                  break;
                                case 2:
                                  text = 'Python';
                                  break;
                                case 3:
                                  text = 'Otro';
                                  break;
                                default:
                                  text = '';
                                  break;
                              }

                              //
                              // =====> AQUÍ ESTÁ LA CORRECCIÓN <=====
                              //
                              return SideTitleWidget(
                                meta: meta, // Se pasa el objeto 'meta' completo
                                child: Text(text, style: style),
                              );
                            },
                            reservedSize: 30,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(show: false),

                      barGroups: [
                        makeGroupData(0, javaVotes, color: Colors.orange),
                        makeGroupData(1, nodeVotes, color: Colors.green),
                        makeGroupData(2, pythonVotes, color: Colors.blue),
                        makeGroupData(3, otherVotes, color: Colors.grey),
                      ],
                    ),
                    swapAnimationDuration: const Duration(milliseconds: 750),
                    swapAnimationCurve: Curves.easeOut,
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          firestoreService.resetPoll();
        },
        tooltip: 'Resetear Votos',
        child: const Icon(Icons.refresh),
      ),
    );
  }

  BarChartGroupData makeGroupData(
    int x,
    double y, {
    Color color = Colors.blue,
  }) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 25,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
        ),
      ],
    );
  }
}
