import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/iuran_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/laporan_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/pengeluaran_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/pembayaran_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/kotak_saran_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/grafik_laporan_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/chat_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/profil_page.dart';
import 'package:tiara_fin/main.dart';

class DashboardWargaPage extends StatefulWidget {
  const DashboardWargaPage({super.key});

  @override
  State<DashboardWargaPage> createState() => _DashboardWargaPageState();
}

class _DashboardWargaPageState extends State<DashboardWargaPage> {
  int _index = 0;
  late PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: 0);
  }

  void _go(int i) {
    setState(() => _index = i);
    _controller.jumpToPage(i);
  }

  final List<IconData> _icons = const [
    Icons.home_rounded,
    Icons.receipt_long_rounded,
    Icons.chat_bubble_outline,
    Icons.report_gmailerrorred,
    Icons.wallet_outlined,
    Icons.payment_outlined,
    Icons.mark_chat_read_outlined,
    Icons.bar_chart_rounded,
    Icons.person_outline_rounded,
  ];

  List<Widget> get _pages => const [
        _HomeWargaDashboard(),
        IuranPage(),
        ChatPage(),
        LaporanPage(isTab: true),
        PengeluaranPage(),
        PembayaranPage(),
        KotakSaranPage(),
        GrafikLaporanPage(),
        ProfilPage(),
      ];

  @override
  Widget build(BuildContext context) {
    final themeCtrl = InheritedThemeController.of(context);
    return Container(
      decoration: BoxDecoration(gradient: kPageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SizedBox(height: 10),
              // NAVBAR HORIZONTAL SCROLL
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _GlassIconNavBar(
                    index: _index,
                    icons: _icons,
                    onTap: _go,
                    isDark: themeCtrl?.isDark ?? false,
                    onToggleDark: (v) => themeCtrl?.onToggle(v),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _index = i),
                  physics: const BouncingScrollPhysics(),
                  children: _pages,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- NAVBAR GLASS
class _GlassIconNavBar extends StatelessWidget {
  final int index;
  final List<IconData> icons;
  final Function(int) onTap;
  final bool isDark;
  final Function(bool) onToggleDark;

  const _GlassIconNavBar({
    required this.index,
    required this.icons,
    required this.onTap,
    required this.isDark,
    required this.onToggleDark,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      borderRadius: BorderRadius.circular(24),
      child: Row(
        children: [
          ...List.generate(icons.length, (i) {
            final selected = i == index;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    icons[i],
                    color: selected ? Colors.white : Colors.white70,
                    size: selected ? 26 : 23,
                  ),
                ),
              ),
            );
          }),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => onToggleDark(!isDark),
            child: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: Colors.white70,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- HOME DASHBOARD
class _HomeWargaDashboard extends StatelessWidget {
  const _HomeWargaDashboard();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final Stream<DocumentSnapshot> userStream = FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .snapshots();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 10),
        Text("Dashboard Warga",
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: Colors.white)),
        const SizedBox(height: 20),
        StreamBuilder<DocumentSnapshot>(
          stream: userStream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox();
            final data = snapshot.data!.data() as Map<String, dynamic>;
            final foto = data['foto_profil'] ?? '';
            final nama = data['nama_lengkap'] ?? 'Warga';
            return GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: (foto != '') ? NetworkImage(foto) : null,
                    child: (foto == '')
                        ? const Icon(Icons.person, color: kBiruPastel, size: 35)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text("Selamat datang, $nama!",
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontSize: 16)),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        // Grafik Keuangan
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Grafik Keuangan Bulanan",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(show: false),
                    barGroups: [
                      BarChartGroupData(x: 0, barRods: [
                        BarChartRodData(
                            toY: 25, color: Colors.greenAccent, width: 22),
                      ]),
                      BarChartGroupData(x: 1, barRods: [
                        BarChartRodData(
                            toY: 18, color: Colors.redAccent, width: 22),
                      ]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
