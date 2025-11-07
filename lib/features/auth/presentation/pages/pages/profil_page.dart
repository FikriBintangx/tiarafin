import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';
import 'package:tiara_fin/navigation/app_routes.dart';

class ProfilPage extends StatefulWidget {
  final bool isTab;
  const ProfilPage({super.key, this.isTab = false});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final user = FirebaseAuth.instance.currentUser;
  bool _refreshingEmail = false;

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) context.go(AppRoutes.login);
  }

  Future<void> _sendVerificationEmail() async {
    try {
      setState(() => _refreshingEmail = true);
      await user?.sendEmailVerification();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email verifikasi dikirim.')),
        );
      }
    } catch (e) {
      debugPrint("Error kirim verifikasi: $e");
    } finally {
      if (mounted) setState(() => _refreshingEmail = false);
    }
  }

  Future<void> _checkVerification() async {
    await user?.reload();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(AppRoutes.login);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final Stream<DocumentSnapshot> userStream = FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .snapshots();

    return WillPopScope(
      onWillPop: () async {
        context.pop();
        return false;
      },
      child: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Stack(
              children: [
                StreamBuilder<DocumentSnapshot>(
                  stream: userStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator(color: kBiruPastel));
                    }
                    if (!snapshot.hasData || !snapshot.data!.exists) {
                      _logout(context);
                      return const Center(child: Text('Data tidak ditemukan.'));
                    }

                    final data = snapshot.data!.data() as Map<String, dynamic>;
                    final foto = data['foto_profil'] ?? '';
                    final nama = data['nama_lengkap'] ?? 'Tanpa Nama';
                    final email = data['email'] ?? '-';
                    final blok = data['blok'] ?? '-';
                    final noHp = data['no_hp'] ?? '-';
                    final verified = user!.emailVerified;

                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const SizedBox(height: 70),
                        Center(
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 55,
                                backgroundColor: kBiruPastel.withOpacity(0.2),
                                backgroundImage: (foto != null && foto != '')
                                    ? NetworkImage(foto)
                                    : null,
                                child: (foto == '')
                                    ? const Icon(Icons.person,
                                        size: 55, color: kBiruPastel)
                                    : null,
                              ),
                              const SizedBox(height: 10),
                              Text(nama,
                                  style:
                                      Theme.of(context).textTheme.titleLarge),
                              Text(email,
                                  style:
                                      Theme.of(context).textTheme.bodyMedium),
                              const SizedBox(height: 8),

                              // STATUS EMAIL VERIFIKASI
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    verified
                                        ? Icons.verified_rounded
                                        : Icons.error_outline,
                                    color: verified
                                        ? Colors.green
                                        : Colors.orangeAccent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    verified
                                        ? 'Email terverifikasi'
                                        : 'Belum diverifikasi',
                                    style: TextStyle(
                                      color: verified
                                          ? Colors.green[300]
                                          : Colors.orangeAccent,
                                    ),
                                  ),
                                  if (!verified)
                                    TextButton(
                                      onPressed: _refreshingEmail
                                          ? null
                                          : _sendVerificationEmail,
                                      child: const Text(
                                        'Kirim Ulang',
                                        style:
                                            TextStyle(color: Colors.blueAccent),
                                      ),
                                    ),
                                  if (!verified)
                                    IconButton(
                                      onPressed: _checkVerification,
                                      icon: const Icon(Icons.refresh,
                                          color: Colors.white, size: 20),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildInfoRow(context, 'Blok Rumah', blok,
                                  Icons.home_outlined),
                              const Divider(color: kPutihBorder),
                              _buildInfoRow(context, 'Nomor HP', noHp,
                                  Icons.phone_outlined),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        GlassButton(
                          text: 'Ubah Data Profil',
                          icon: Icons.edit_outlined,
                          onPressed: () => context.go(AppRoutes.editProfil),
                        ),
                        const SizedBox(height: 16),
                        GlassButton(
                          text: 'Kotak Saran',
                          icon: Icons.feedback_outlined,
                          onPressed: () => context.go(AppRoutes.kotakSaran),
                        ),
                        const SizedBox(height: 16),
                        GlassButton(
                          text: 'Pengaturan',
                          icon: Icons.settings_outlined,
                          onPressed: () => context.go(AppRoutes.settings),
                        ),
                        const SizedBox(height: 16),
                        GlassButton(
                          text: 'Logout',
                          icon: Icons.logout,
                          color: Colors.red.withOpacity(0.3),
                          onPressed: () => _logout(context),
                        ),
                        const SizedBox(height: 80),
                      ],
                    );
                  },
                ),

                // Floating Back Button
                Positioned(
                  top: 16,
                  left: 16,
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context, String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: kTextSecondary, size: 20),
          const SizedBox(width: 12),
          Text(title, style: Theme.of(context).textTheme.bodyMedium),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  color: kTextPrimary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
