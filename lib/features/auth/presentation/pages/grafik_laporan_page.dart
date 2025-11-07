import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_back_button.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';

class GrafikLaporanPage extends StatefulWidget {
  const GrafikLaporanPage({super.key});

  @override
  State<GrafikLaporanPage> createState() => _GrafikLaporanPageState();
}

class _GrafikLaporanPageState extends State<GrafikLaporanPage> {
  bool _loading = true;
  String _filterStatus = 'Semua';
  Map<String, int> _statusCount = {};
  Map<String, int> _monthlyCount = {}; // key: yyyy-MM

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    Query q = FirebaseFirestore.instance
        .collection('laporan')
        .orderBy('tanggal', descending: true);

    if (_filterStatus != 'Semua') {
      q = q.where('status', isEqualTo: _filterStatus);
    }

    final snap = await q.get();

    final statusMap = <String, int>{};
    final monthMap = <String, int>{};

    for (final d in snap.docs) {
      final data = d.data() as Map<String, dynamic>;

      // status
      final s = (data['status'] ?? 'Terkirim') as String;
      statusMap[s] = (statusMap[s] ?? 0) + 1;

      // bulan
      final ts = data['tanggal'];
      if (ts is Timestamp) {
        final dt = ts.toDate();
        final k = DateFormat('yyyy-MM').format(dt);
        monthMap[k] = (monthMap[k] ?? 0) + 1;
      }
    }

    // keep last 12 months sorted
    final months = monthMap.keys.toList()..sort();
    final recent12 =
        months.length > 12 ? months.sublist(months.length - 12) : months;
    final recentMap = {for (final k in recent12) k: monthMap[k]!};

    setState(() {
      _statusCount = statusMap;
      _monthlyCount = recentMap;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final statuses = [
      'Semua',
      'Terkirim',
      'Diterima',
      'Diproses',
      'Selesai',
      'Ditolak'
    ];

    return Container(
      decoration: BoxDecoration(gradient: kPageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const GlassBackButton(),
                      Text('Grafik Laporan',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 36),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Filter
                  GlassCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.filter_alt_outlined,
                            color: kTextSecondary),
                        const SizedBox(width: 8),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _filterStatus,
                            dropdownColor: Colors.black87,
                            items: statuses
                                .map((s) =>
                                    DropdownMenuItem(value: s, child: Text(s)))
                                .toList(),
                            onChanged: (v) async {
                              setState(() {
                                _filterStatus = v ?? 'Semua';
                                _loading = true;
                              });
                              await _load();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (_loading)
                    const SizedBox(
                      height: 220,
                      child: Center(
                          child: CircularProgressIndicator(color: kBiruPastel)),
                    )
                  else ...[
                    // BAR - per status
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Jumlah Laporan per Status',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 10),
                          _StatusBar(statusCount: _statusCount),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // LINE - tren bulanan
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tren Laporan 12 Bulan Terakhir',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 10),
                          _MonthlyLine(monthlyCount: _monthlyCount),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.statusCount});
  final Map<String, int> statusCount;

  @override
  Widget build(BuildContext context) {
    final statuses = ['Terkirim', 'Diterima', 'Diproses', 'Selesai', 'Ditolak'];
    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: true)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final idx = v.toInt();
                  if (idx < 0 || idx >= statuses.length)
                    return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(statuses[idx],
                        style:
                            const TextStyle(fontSize: 10, color: Colors.white)),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(statuses.length, (i) {
            final val = (statusCount[statuses[i]] ?? 0).toDouble();
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: val,
                  width: 18,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _MonthlyLine extends StatelessWidget {
  const _MonthlyLine({required this.monthlyCount});
  final Map<String, int> monthlyCount;

  @override
  Widget build(BuildContext context) {
    final months = monthlyCount.keys.toList()..sort();
    final spots = <FlSpot>[];
    for (int i = 0; i < months.length; i++) {
      spots
          .add(FlSpot(i.toDouble(), (monthlyCount[months[i]] ?? 0).toDouble()));
    }

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: true)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final idx = v.toInt();
                  if (idx < 0 || idx >= months.length) return const SizedBox();
                  // label bulan: ambil MM
                  return Text(
                    months[idx].split('-').last,
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.cyanAccent.withOpacity(0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
