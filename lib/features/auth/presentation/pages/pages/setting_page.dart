import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  bool _notifIuran = true;
  bool _notifUmum = true;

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
          body: SafeArea(
            child: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const SizedBox(height: 70),
                    Text('Notifikasi',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: const Text('Pengingat Iuran',
                                style: TextStyle(color: kTextPrimary)),
                            subtitle: const Text('Dapatkan pengingat otomatis',
                                style: TextStyle(color: kTextSecondary)),
                            value: _notifIuran,
                            onChanged: (v) => setState(() => _notifIuran = v),
                          ),
                          const Divider(color: kPutihBorder),
                          SwitchListTile(
                            title: const Text('Pengumuman Umum',
                                style: TextStyle(color: kTextPrimary)),
                            subtitle: const Text('Info dan kegiatan RT',
                                style: TextStyle(color: kTextSecondary)),
                            value: _notifUmum,
                            onChanged: (v) => setState(() => _notifUmum = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Akun',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    GlassButton(
                      text: 'Logout',
                      onPressed: () {},
                      icon: Icons.logout,
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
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
      ),
    );
  }
}
