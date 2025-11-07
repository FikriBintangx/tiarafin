// lib/navigation/app_routes.dart
// =======================================
// ROUTING MASTER TIARA_FIN
// =======================================

class AppRoutes {
  // --- AUTH ---
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';

  // --- DASHBOARD ---
  static const String dashboardAdmin = '/admin/dashboard';
  static const String dashboardWarga = '/warga/dashboard';

  // --- ADMIN AREA ---
  static const String dataWarga = '/admin/warga';
  static const String laporan = '/admin/laporan';
  static const String pengeluaran = '/admin/pengeluaran';
  static const String pengumuman = '/admin/pengumuman';
  static const String grafikLaporan = '/admin/grafik-laporan'; // BARU

  // --- WARGA AREA ---
  static const String iuran = '/warga/iuran';
  static const String pembayaran = '/warga/pembayaran';
  static const String riwayat = '/warga/riwayat';
  static const String kotakSaran = '/warga/saran';
  static const String chat = '/warga/chat';
  static const String absensi = '/warga/absensi';
  static const String profil = '/warga/profil';
  static const String settings = '/warga/settings';
  static const String editProfil =
      '/warga/profil/edit'; // Rute untuk edit profil

  // --- DETAIL / SUBPAGE TAMBAHAN ---
  static const String laporanDetail =
      '/laporan/detail'; // opsional jika nanti dipakai untuk detail laporan
  static const String pengeluaranDetail = '/pengeluaran/detail';
  static const String pengumumanDetail = '/pengumuman/detail';
  static const String grafikKeuangan = '/admin/grafik-keuangan';
}
