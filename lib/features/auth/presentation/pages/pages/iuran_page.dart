import 'package:flutter/material.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';
import 'package:go_router/go_router.dart'; // <-- IMPORT GO_ROUTER
import 'package:tiara_fin/navigation/app_routes.dart'; // <-- IMPORT APP_ROUTES

class IuranPage extends StatelessWidget {
  final bool isTab;
  const IuranPage({super.key, this.isTab = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: kPageGradient),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        appBar: isTab ? null : AppBar(title: const Text('Iuran')),
        body: SafeArea(
          bottom: isTab,
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              if (isTab) const SizedBox(height: 20),
              Text(
                'Iuran Anda',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tagihan Bulan Ini (November 2025)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Rp 100.000',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: kBiruPastel,
                            fontSize: 28,
                          ),
                    ),
                    const SizedBox(height: 16),
                    GlassButton(
                      text: 'Bayar Sekarang',
                      onPressed: () {
                        context.go(AppRoutes.pembayaran); // <-- AKTIFKAN TOMBOL
                      },
                      icon: Icons.payment,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Riwayat Iuran',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              _buildRiwayatIuran('Oktober 2025', 'Lunas'),
              _buildRiwayatIuran('September 2025', 'Lunas'),
              _buildRiwayatIuran('Agustus 2025', 'Lunas'),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRiwayatIuran(String bulan, String status) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: kTextSecondary),
            const SizedBox(width: 16),
            Text(
              bulan,
              style: const TextStyle(
                  color: kTextPrimary, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              status,
              style: TextStyle(
                  color: Colors.green[700], fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
