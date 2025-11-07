import 'package:flutter/material.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:tiara_fin/navigation/app_routes.dart';
// Import Firebase untuk logika auth
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Hapus print()
    _checkAuthStatus();
  }

  void _checkAuthStatus() async {
    // Hapus print()
    await Future.delayed(const Duration(seconds: 3));

    // --- LOGIKA CEK LOGIN ASLI (DIAKTIFKAN LAGI) ---
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (mounted) {
      if (currentUser != null) {
        // User sudah login, cek role-nya di Firestore
        try {
          final DocumentSnapshot userData = await FirebaseFirestore.instance
              .collection('users')
              .doc(currentUser.uid)
              .get();

          if (userData.exists) {
            final String role =
                (userData.data() as Map<String, dynamic>)['role'];
            if (role == 'Admin' || role == 'Bendahara' || role == 'Ketua RT') {
              context.go(AppRoutes.dashboardAdmin); // Ke dashboard Admin
            } else {
              context.go(AppRoutes.dashboardWarga); // Ke dashboard Warga
            }
          } else {
            // Data user tidak ada di firestore, lempar ke login
            context.go(AppRoutes.login);
          }
        } catch (e) {
          // Gagal ambil data, lempar ke login
          print("Error cek role: $e");
          context.go(AppRoutes.login);
        }
      } else {
        // Belum ada user, lempar ke login
        context.go(AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Hapus print()
    return Scaffold(
      body: Container(
        // --- EFEK GRADASI DIKEMBALIKAN ---
        decoration: BoxDecoration(gradient: kPageGradient), // <-- Diaktifkan
        // color: kScaffoldBackground, // <-- Dihapus
        // ------------------------------------
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FlutterLogo(size: 100, textColor: kBiruPastel),
              const SizedBox(height: 20),
              Text(
                'TiaraFin',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 32,
                      color: kTextPrimary,
                    ),
              ),
              const SizedBox(height: 10),
              const CircularProgressIndicator(color: kBiruPastel),
            ],
          ),
        ),
      ),
    );
  }
}
