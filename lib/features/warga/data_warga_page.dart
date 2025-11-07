import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/widgets/glass_back_button.dart';

class DataWargaPage extends StatelessWidget {
  const DataWargaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Stream<QuerySnapshot> wargaStream =
        FirebaseFirestore.instance.collection('users').snapshots();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    const Text(
                      'Data Warga',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: wargaStream,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child:
                                  CircularProgressIndicator(color: kBiruPastel),
                            );
                          }
                          if (!snapshot.hasData ||
                              snapshot.data!.docs.isEmpty) {
                            return const Center(
                              child: Text(
                                'Belum ada data warga.',
                                style: TextStyle(color: Colors.white70),
                              ),
                            );
                          }

                          return ListView(
                            children: snapshot.data!.docs.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: GlassCard(
                                  child: ListTile(
                                    title: Text(
                                      data['nama_lengkap'] ?? 'Tanpa Nama',
                                      style:
                                          const TextStyle(color: kTextPrimary),
                                    ),
                                    subtitle: Text(
                                      'Blok: ${data['blok'] ?? '-'}',
                                      style: const TextStyle(
                                          color: kTextSecondary),
                                    ),
                                    trailing: const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 16,
                                      color: kTextSecondary,
                                    ),
                                    onTap: () {},
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // === Tombol Back kaca ===
              const Positioned(
                top: 16,
                left: 16,
                child: GlassBackButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
