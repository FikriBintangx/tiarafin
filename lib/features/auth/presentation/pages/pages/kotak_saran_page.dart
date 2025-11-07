import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';

class KotakSaranPage extends StatefulWidget {
  const KotakSaranPage({super.key});

  @override
  State<KotakSaranPage> createState() => _KotakSaranPageState();
}

class _KotakSaranPageState extends State<KotakSaranPage> {
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;

  void _kirim() async {
    if (_controller.text.trim().isEmpty) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Saran berhasil dikirim!'),
    ));
    setState(() {
      _loading = false;
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        context.pop();
        return false;
      },
      child: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const SizedBox(height: 70),
                    Text('Kotak Saran',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        controller: _controller,
                        maxLines: 6,
                        decoration: const InputDecoration(
                          hintText: 'Tulis saran atau masukan Anda...',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    GlassButton(
                      text: _loading ? 'Mengirim...' : 'Kirim Saran',
                      icon: Icons.send_rounded,
                      onPressed: _loading ? null : _kirim,
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),

              // Floating back
              Positioned(
                top: 16,
                left: 16,
                child: IgnorePointer(
                  ignoring: false,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
