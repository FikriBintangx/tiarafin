import 'package:go_router/go_router.dart';
import 'package:tiara_fin/features/auth/presentation/pages/grafik-keuangan.dart';
import 'package:tiara_fin/navigation/app_routes.dart';

// Import semua halaman dari .../auth/presentation/pages/pages/
import 'package:tiara_fin/features/auth/presentation/pages/pages/splash_screen.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/login_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/register_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/dashboard_admin_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/dashboard_warga_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/iuran_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/pembayaran_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/riwayat_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/pengeluaran_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/laporan_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/pengumuman_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/kotak_saran_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/chat_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/absensi_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/profil_page.dart';
import 'package:tiara_fin/features/auth/presentation/pages/pages/setting_page.dart';

// Import dari .../warga/
import 'package:tiara_fin/features/warga/data_warga_page.dart';

// Import halaman edit profil (buat file ini nanti di Langkah 3)
import 'package:tiara_fin/features/auth/presentation/pages/pages/edit_profil_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.dashboardAdmin,
        builder: (context, state) => const DashboardAdminPage(),
      ),
      GoRoute(
        path: AppRoutes.dashboardWarga,
        builder: (context, state) => const DashboardWargaPage(),
      ),
      GoRoute(
        path: AppRoutes.dataWarga,
        builder: (context, state) => const DataWargaPage(),
      ),
      GoRoute(
        path: AppRoutes.iuran,
        builder: (context, state) => const IuranPage(),
      ),
      GoRoute(
        path: AppRoutes.pembayaran,
        builder: (context, state) => const PembayaranPage(),
      ),
      GoRoute(
        path: AppRoutes.riwayat,
        builder: (context, state) => const RiwayatPage(),
      ),
      GoRoute(
        path: AppRoutes.pengeluaran,
        builder: (context, state) => const PengeluaranPage(),
      ),
      GoRoute(
        path: AppRoutes.laporan,
        builder: (context, state) => const LaporanPage(),
      ),
      GoRoute(
        path: AppRoutes.pengumuman,
        builder: (context, state) => const PengumumanPage(),
      ),
      GoRoute(
        path: AppRoutes.kotakSaran,
        builder: (context, state) => const KotakSaranPage(),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (context, state) => const ChatPage(),
      ),
      GoRoute(
        path: AppRoutes.absensi,
        builder: (context, state) => const AbsensiPage(),
      ),
      GoRoute(
        path: AppRoutes.profil,
        builder: (context, state) => const ProfilPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingPage(),
      ),
      GoRoute(
        path: AppRoutes.grafikKeuangan,
        builder: (context, state) => const GrafikKeuanganPage(),
      ),

      // --- RUTE BARU ---
      GoRoute(
        path: AppRoutes.editProfil,
        builder: (context, state) => const EditProfilPage(),
      ),
    ],
  );
}
