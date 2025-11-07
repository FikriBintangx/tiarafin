import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_back_button.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';

class GrafikKeuanganPage extends StatefulWidget {
  const GrafikKeuanganPage({super.key});

  @override
  State<GrafikKeuanganPage> createState() => _GrafikKeuanganPageState();
}

class _GrafikKeuanganPageState extends State<GrafikKeuanganPage> {
  bool _loading = true;
  Map<String, double> _iuranBulanan = {};
  Map<String, double> _pengeluaranBulanan = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final iuranSnap = await FirebaseFirestore.instance
        .collection('iuran')
        .orderBy('tanggal', descending: false)
        .get();

    final pengSnap = await FirebaseFirestore.instance
        .collection('pengeluaran')
        .orderBy('tanggal', descending: false)
        .get();

    final iuranMap = <String, double>{};
    final pengMap = <String, double>{};

    for (final d in iuranSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final ts = data['tanggal'];
      final j = (data['jumlah'] ?? 0).toDouble();
      if (ts is Timestamp) {
        final k = DateFormat('yyyy-MM').format(ts.toDate());
        iuranMap[k] = (iuranMap[k] ?? 0) + j;
      }
    }

    for (final d in pengSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final ts = data['tanggal'];
      final j = (data['jumlah'] ?? 0).toDouble();
      if (ts is Timestamp) {
        final k = DateFormat('yyyy-MM').format(ts.toDate());
        pengMap[k] = (pengMap[k] ?? 0) + j;
      }
    }

    final allMonths = {...iuranMap.keys, ...pengMap.keys}.toList()..sort();
    final last12 = allMonths.length > 12
        ? allMonths.sublist(allMonths.length - 12)
        : allMonths;

    final filteredIuran = {for (final k in last12) k: iuranMap[k] ?? 0};
    final filteredPeng = {for (final k in last12) k: pengMap[k] ?? 0};

    setState(() {
      _iuranBulanan = filteredIuran;
      _pengeluaranBulanan = filteredPeng;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final months = _iuranBulanan.keys.toList()..sort();

    return Container(
      decoration: BoxDecoration(gradient: kPageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const GlassBackButton(),
                  Text(
                    'Grafik Keuangan Bulanan',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 16),
              if (_loading)
                const SizedBox(
                  height: 220,
                  child: Center(
                      child: CircularProgressIndicator(color: kBiruPastel)),
                )
              else
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Iuran Masuk vs Pengeluaran (12 Bulan Terakhir)',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 260,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (v, _) {
                                    final idx = v.toInt();
                                    if (idx < 0 || idx >= months.length) {
                                      return const SizedBox();
                                    }
                                    return Text(
                                      months[idx].split('-').last,
                                      style: const TextStyle(
                                          fontSize: 10, color: Colors.white),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: true),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            lineBarsData: [
                              // Iuran (Hijau)
                              LineChartBarData(
                                spots: List.generate(months.length, (i) {
                                  final v = _iuranBulanan[months[i]] ?? 0;
                                  return FlSpot(i.toDouble(), v / 1000);
                                }),
                                isCurved: true,
                                color: Colors.greenAccent,
                                barWidth: 3,
                                dotData: const FlDotData(show: true),
                              ),
                              // Pengeluaran (Merah)
                              LineChartBarData(
                                spots: List.generate(months.length, (i) {
                                  final v = _pengeluaranBulanan[months[i]] ?? 0;
                                  return FlSpot(i.toDouble(), v / 1000);
                                }),
                                isCurved: true,
                                color: Colors.redAccent,
                                barWidth: 3,
                                dotData: const FlDotData(show: true),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: const [
                          Icon(Icons.circle,
                              color: Colors.greenAccent, size: 10),
                          SizedBox(width: 4),
                          Text('Iuran Masuk',
                              style: TextStyle(
                                  color: kTextSecondary, fontSize: 12)),
                          SizedBox(width: 12),
                          Icon(Icons.circle, color: Colors.redAccent, size: 10),
                          SizedBox(width: 4),
                          Text('Pengeluaran',
                              style: TextStyle(
                                  color: kTextSecondary, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
