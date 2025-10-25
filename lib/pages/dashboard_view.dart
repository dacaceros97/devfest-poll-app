// lib/pages/dashboard_view.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devfest_poll_app/service/firestore_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late final FirestoreService firestoreService;
  final String _adminKeyword = "tecnologiagoogle";
  bool _isAuthCheckDone = false;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    firestoreService = context.read<FirestoreService>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final argument = ModalRoute.of(context)?.settings.arguments as String?;

      if (argument == _adminKeyword) {
        setState(() {
          _isAdmin = true;
          _isAuthCheckDone = true;
        });
      } else {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAuthCheckDone || !_isAdmin) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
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
          final optionsMap = {0: 'java', 1: 'node', 2: 'python', 3: 'other'};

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
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchCallback: (event, response) {
                          if (event.isInterestedForInteractions &&
                              response != null &&
                              response.spot != null) {
                            final index = response.spot!.touchedBarGroupIndex;
                            final optionId = optionsMap[index];
                            final optionName = _getOptionName(optionId);

                            if (optionId != null) {
                              _showVotersList(context, optionId, optionName);
                            }
                          }
                        },
                      ),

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
                              return SideTitleWidget(
                                meta: meta,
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
        onPressed: () => firestoreService.resetPoll(),
        tooltip: 'Resetear Votos',
        child: const Icon(Icons.refresh),
      ),
    );
  }

  void _showVotersList(
    BuildContext context,
    String optionId,
    String optionName,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Container(
          height: 400,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Votantes por: $optionName",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              Expanded(
                child: FutureBuilder<QuerySnapshot>(
                  future: firestoreService.getVotersForOption(optionId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text("Aún no hay votos para esta opción."),
                      );
                    }

                    final docs = snapshot.data!.docs;

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final vote = docs[index].data() as Map<String, dynamic>;
                        final alias = vote['alias'] ?? 'anónimo';
                        final timestamp = (vote['timestamp'] as Timestamp?)
                            ?.toDate();

                        return ListTile(
                          leading: const Icon(Icons.person_outline),
                          title: Text(
                            alias,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            timestamp != null
                                ? DateFormat.yMd().add_jms().format(timestamp)
                                : 'Sin fecha',
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getOptionName(String? optionId) {
    switch (optionId) {
      case 'java':
        return 'Java / Spring';
      case 'node':
        return 'Node.js / Express';
      case 'python':
        return 'Python / Django';
      case 'other':
        return 'Otro';
      default:
        return '';
    }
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
