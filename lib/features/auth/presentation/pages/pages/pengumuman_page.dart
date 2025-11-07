import 'package:flutter/material.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import '../../../../../core/widgets/glass_card.dart';

class PengumumanPage extends StatelessWidget {
  const PengumumanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: kPageGradient),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Pengumuman'),
          actions: [
            IconButton(
              // Hanya untuk Admin
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {},
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              const SizedBox(height: 20),
              _buildPengumumanCard(
                context,
                'Kerja Bakti Bulanan',
                'Minggu, 10 Nov 2025. Diharapkan kehadiran seluruh warga...',
              ),
              _buildPengumumanCard(
                context,
                'Perlombaan 17 Agustus',
                'Pendaftaran lomba akan dibuka mulai 1 Agustus...',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPengumumanCard(BuildContext context, String judul, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              judul,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Oleh: Admin RT - 5 Nov 2025',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: kTextSecondary),
            ),
            const Divider(height: 24, color: kPutihBorder),
            Text(
              isi,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Baca Selengkapnya',
                style:
                    TextStyle(color: kBiruPastel, fontWeight: FontWeight.w600),
              ),
            )
          ],
        ),
      ),
    );
  }
}
