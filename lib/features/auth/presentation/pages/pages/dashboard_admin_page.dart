import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/navigation/app_routes.dart';
import 'package:intl/intl.dart';

class DashboardAdminPage extends StatefulWidget {
  const DashboardAdminPage({super.key});

  @override
  State<DashboardAdminPage> createState() => _DashboardAdminPageState();
}

class _DashboardAdminPageState extends State<DashboardAdminPage> {
  final _auth = FirebaseAuth.instance;

  Future<void> _logout(BuildContext context) async {
    await _auth.signOut();
    if (context.mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: kPageGradient),
      child: Scaffold(
        extendBody: true,
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              // HEADER — tanpa back button (FIXED)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Dashboard Admin',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  GlassButton(
                    text: 'Logout',
                    icon: Icons.logout_rounded,
                    color: Colors.red.withOpacity(0.25),
                    borderRadius: 16,
                    onPressed: () => _logout(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // === RINGKASAN KEUANGAN ===
              Text('Ringkasan Keuangan',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              const _KeuanganCard(),

              const SizedBox(height: 24),

              // === ANALITIK ===
              Text('Analitik Keuangan',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Grafik Keuangan Bulanan',
                      style: TextStyle(color: kTextPrimary, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Icon(Icons.show_chart_rounded,
                          color: kBiruPastel, size: 40),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GlassButton(
                        text: 'Lihat Grafik Lengkap',
                        icon: Icons.bar_chart_rounded,
                        onPressed: () => context.push(AppRoutes.grafikKeuangan),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // === AKSI CEPAT ===
              Text('Aksi Cepat',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: [
                  _actionTile(
                    title: 'Data Warga',
                    icon: Icons.people_outline,
                    onTap: () => context.push(AppRoutes.dataWarga),
                  ),
                  _actionTile(
                    title: 'Iuran',
                    icon: Icons.payments_outlined,
                    onTap: () => context.push(AppRoutes.iuran),
                  ),
                  _actionTile(
                    title: 'Pengeluaran',
                    icon: Icons.receipt_long_outlined,
                    onTap: () => context.push(AppRoutes.pengeluaran),
                  ),
                  _actionTile(
                    title: 'Laporan Warga',
                    icon: Icons.report_problem_outlined,
                    onTap: () => context.push(AppRoutes.laporan),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionTile(
      {required String title,
      required IconData icon,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: kBiruPastel, size: 32),
            const SizedBox(height: 12),
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _KeuanganCard extends StatelessWidget {
  const _KeuanganCard();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('iuran').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const GlassCard(
            child: Center(
              child: CircularProgressIndicator(color: kBiruPastel),
            ),
          );
        }

        final docs = snap.data!.docs;
        double total = 0;
        double tunggakan = 0;
        int lunas = 0;

        for (final d in docs) {
          final m = d.data() as Map<String, dynamic>;
          final jumlah = (m['jumlah'] ?? 0).toDouble();
          total += jumlah;
          if (m['status'] == 'Lunas') {
            lunas++;
          } else {
            tunggakan += jumlah;
          }
        }

        return GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Saldo Kas',
                  style: TextStyle(color: kTextPrimary, fontSize: 15)),
              const SizedBox(height: 8),
              Text(
                NumberFormat.currency(
                        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
                    .format(total - tunggakan),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.green[700],
                      fontWeight: FontWeight.w800,
                      fontSize: 26,
                    ),
              ),
              const Divider(height: 28, color: kPutihBorder),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _stat('Warga Lunas', '$lunas', kBiruPastel),
                  _stat(
                      'Tunggakan',
                      NumberFormat.currency(
                              locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
                          .format(tunggakan),
                      Colors.red[700]!),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stat(String title, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(color: kTextSecondary, fontSize: 13)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
              color: color, fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
