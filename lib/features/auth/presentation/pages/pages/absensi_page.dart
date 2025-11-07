import 'package:flutter/material.dart';
// Import yang hilang
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';
import 'package:mobile_scanner/mobile_scanner.dart'; // Import scanner

class AbsensiPage extends StatefulWidget {
  const AbsensiPage({super.key});

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  String? scanResult;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Absensi QR')),
      body: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: Stack(
          children: [
            // Scanner
            MobileScanner(
              onDetect: (capture) {
                final List<Barcode> barcodes = capture.barcodes;
                if (barcodes.isNotEmpty && scanResult == null) {
                  setState(() {
                    scanResult = barcodes.first.rawValue ?? 'Gagal Scan';
                  });
                  _showScanResult();
                }
              },
            ),
            // Overlay Kaca
            Center(
              child: GlassCard(
                width: 250,
                height: 250,
                color: Colors.transparent,
                borderRadius: 20, // ubah dari kPutihBorder.withOpacity(0.8)
                child: const Center(
                  child: Text(
                    'Arahkan kamera ke QR Code',
                    style: TextStyle(
                      color: kTextPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showScanResult() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return GlassCard(
          borderRadius: 20,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_outline,
                    color: Colors.green[700], size: 60),
                const SizedBox(height: 16),
                Text(
                  'Absen Berhasil!',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Nama: Fikri\nKegiatan: Kerja Bakti\nHasil Scan: $scanResult',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                GlassButton(
                  text: 'Tutup',
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                      scanResult = null; // Reset untuk scan lagi
                    });
                  },
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
