import 'package:flutter/material.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import '../../../../../core/widgets/glass_card.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: kPageGradient),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Riwayat Transaksi')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              const SizedBox(height: 20),
              Text(
                'Semua Transaksi Anda',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildRiwayatCard(
                'Iuran Oktober 2025',
                '1 Nov 2025',
                'Rp 100.000',
                true,
              ),
              _buildRiwayatCard(
                'Iuran September 2025',
                '1 Okt 2025',
                'Rp 100.000',
                true,
              ),
              _buildRiwayatCard(
                'Iuran Agustus 2025',
                '1 Sep 2025',
                'Rp 100.000',
                true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRiwayatCard(
      String judul, String tanggal, String jumlah, bool sukses) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: GlassCard(
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: sukses
                  ? Colors.green.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
              child: Icon(
                sukses ? Icons.check_circle_outline : Icons.error_outline,
                color: sukses ? Colors.green[700] : Colors.red[700],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      color: kTextPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(tanggal,
                      style:
                          const TextStyle(color: kTextSecondary, fontSize: 12)),
                ],
              ),
            ),
            Text(
              jumlah,
              style: const TextStyle(
                color: kTextPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
