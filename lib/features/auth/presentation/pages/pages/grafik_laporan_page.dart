import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';

/// ===============================
/// GRAFIK LAPORAN WARGA (ADMIN)
/// ===============================
/// - Menampilkan ringkasan laporan berdasarkan status:
///   Terkirim, Diterima, Diproses, Selesai, Ditolak
/// - Menggunakan FL Chart (pie & bar)
/// - Real-time dari Firestore
class GrafikLaporanPage extends StatefulWidget {
  const GrafikLaporanPage({super.key});

  @override
  State<GrafikLaporanPage> createState() => _GrafikLaporanPageState();
}

class _GrafikLaporanPageState extends State<GrafikLaporanPage> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<QuerySnapshot>(
        stream: _db.collection('laporan').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: kBiruPastel),
            );
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('Belum ada data laporan.'));
          }

          // Hitung total per status
          final statusCount = {
            'Terkirim': 0,
            'Diterima': 0,
            'Diproses': 0,
            'Selesai': 0,
            'Ditolak': 0,
          };

          for (var d in docs) {
            final s = d['status'] ?? 'Terkirim';
            if (statusCount.containsKey(s)) {
              statusCount[s] = statusCount[s]! + 1;
            }
          }

          final total = statusCount.values.fold<int>(0, (a, b) => a + b);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Analisis Laporan Warga',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 12),

              // === Pie Chart (Distribusi Laporan) ===
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Distribusi Status Laporan',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: kTextPrimary),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 250,
                      child: PieChart(
                        PieChartData(
                          sections: _buildPieSections(statusCount),
                          sectionsSpace: 2,
                          centerSpaceRadius: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: statusCount.keys.map((k) {
                        return _LegendItem(
                          color: _statusColor(k),
                          label:
                              '$k (${statusCount[k]} / ${((statusCount[k]! / total) * 100).toStringAsFixed(1)}%)',
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // === Bar Chart (Jumlah per status) ===
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Jumlah Laporan per Status',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: kTextPrimary),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 240,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceEvenly,
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, meta) {
                                  final status =
                                      statusCount.keys.elementAt(v.toInt());
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      status.substring(0, 3),
                                      style: const TextStyle(
                                          color: kTextSecondary, fontSize: 11),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          barGroups: List.generate(
                            statusCount.length,
                            (i) {
                              final key = statusCount.keys.elementAt(i);
                              return BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: statusCount[key]!.toDouble(),
                                    color: _statusColor(key),
                                    width: 18,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ===============================
  // WIDGET PEMBANTU
  // ===============================

  List<PieChartSectionData> _buildPieSections(Map<String, int> data) {
    return data.entries
        .map((e) {
          final value = e.value.toDouble();
          if (value == 0) return null;
          return PieChartSectionData(
            color: _statusColor(e.key),
            value: value,
            title: e.key.substring(0, 3),
            radius: 60,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          );
        })
        .whereType<PieChartSectionData>()
        .toList();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Terkirim':
        return Colors.amber;
      case 'Diterima':
        return Colors.lightGreen;
      case 'Diproses':
        return Colors.blueAccent;
      case 'Selesai':
        return Colors.green;
      case 'Ditolak':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }
}

// ===============================
// LEGEND ITEM
// ===============================
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(color: kTextSecondary, fontSize: 12)),
      ],
    );
  }
}
