import 'package:flutter/material.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';
import 'package:go_router/go_router.dart';
import 'package:tiara_fin/navigation/app_routes.dart';
// IMPORT FIREBASE
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  // --- LOGIKA LOGIN ---
  Future<void> _signIn() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Coba login ke Firebase Auth
      final userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (userCredential.user != null && mounted) {
        final uid = userCredential.user!.uid;

        // 2. Ambil data 'role' dari Firestore
        final userData =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();

        if (!userData.exists) {
          throw Exception(
              "Data profil pengguna tidak ditemukan. Hubungi Admin.");
        }

        // 3. Cek role dan arahkan
        final String role = (userData.data() as Map<String, dynamic>)['role'];
        if (role == 'Admin' || role == 'Bendahara' || role == 'Ketua RT') {
          context.go(AppRoutes.dashboardAdmin);
        } else {
          context.go(AppRoutes.dashboardWarga);
        }
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Login gagal. Coba lagi.';
      if (e.code == 'user-not-found') {
        message = 'Email tidak terdaftar.';
      } else if (e.code == 'wrong-password') {
        message = 'Password salah.';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
  // --- END LOGIKA LOGIN ---

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Login')),
      body: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              const SizedBox(height: 60),
              Text(
                'Selamat Datang',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 8),
              Text(
                'Silakan masuk ke akun Anda',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _passwordController,
                      label: 'Password',
                      icon: Icons.lock_outlined,
                      isPassword: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: kBiruPastel))
                  : GlassButton(
                      text: 'Login',
                      onPressed: _signIn, // <-- Sambungkan ke logika login
                    ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  context.go(AppRoutes.register); // <-- Sambungkan ke navigasi
                },
                child: const Text('Belum punya akun? Daftar',
                    style: TextStyle(color: kTextSecondary)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: kTextPrimary),
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kTextSecondary),
        prefixIcon: Icon(icon, color: kTextSecondary, size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: kPutihBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: kBiruPastel, width: 2),
        ),
      ),
    );
  }
}
