import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =====================================================
  // 1. CREATE / TAMBAH DATA
  // =====================================================

  Future<void> tambahPesanChat(String userId, String nama, String teks) async {
    try {
      await _db.collection('chat_forum').add({
        'userId': userId,
        'nama': nama,
        'teks': teks,
        'createdAt': Timestamp.now(),
      });
    } catch (e) {
      print("Error menambah pesan chat: $e");
    }
  }

  Future<void> buatTagihanIuran(
      String userId, int bulan, int tahun, double jumlah) async {
    try {
      await _db.collection('iuran').add({
        'userId': userId,
        'bulan': bulan,
        'tahun': tahun,
        'jumlah': jumlah,
        'status': 'Belum Bayar',
      });
    } catch (e) {
      print("Error membuat tagihan: $e");
    }
  }

  Future<void> tambahPengumuman(
      String judul, String isi, String dibuatOleh) async {
    try {
      await _db.collection('pengumuman').add({
        'judul': judul,
        'isi': isi,
        'dibuatOleh': dibuatOleh,
        'tanggal': Timestamp.now(),
      });
    } catch (e) {
      print("Error menambah pengumuman: $e");
    }
  }

  Future<void> tambahUserBaru(
      String userId, String namaLengkap, String blok) async {
    try {
      await _db.collection('users').doc(userId).set({
        'nama_lengkap': namaLengkap,
        'blok': blok,
        'foto_profil': '',
        'dibuat_pada': Timestamp.now(),
      });
    } catch (e) {
      print("Error menambah user baru: $e");
    }
  }

  // =====================================================
  // 2. READ / AMBIL DATA
  // =====================================================

  Future<DocumentSnapshot?> getUserProfile(String userId) async {
    try {
      final doc = await _db.collection('users').doc(userId).get();
      if (doc.exists) return doc;
      return null;
    } catch (e) {
      print("Error mengambil user: $e");
      return null;
    }
  }

  Future<QuerySnapshot?> getSemuaPengumuman() async {
    try {
      return await _db
          .collection('pengumuman')
          .orderBy('tanggal', descending: true)
          .get();
    } catch (e) {
      print("Error mengambil pengumuman: $e");
      return null;
    }
  }

  Future<QuerySnapshot?> getIuranMilikUser(String userId) async {
    try {
      return await _db
          .collection('iuran')
          .where('userId', isEqualTo: userId)
          .orderBy('tahun', descending: true)
          .orderBy('bulan', descending: true)
          .get();
    } catch (e) {
      print("Error mengambil iuran: $e");
      return null;
    }
  }

  Stream<QuerySnapshot> getStreamChatForum() {
    return _db
        .collection('chat_forum')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();
  }

  Future<QuerySnapshot?> getSemuaUser() async {
    try {
      return await _db.collection('users').orderBy('nama_lengkap').get();
    } catch (e) {
      print("Error mengambil semua user: $e");
      return null;
    }
  }

  // =====================================================
  // 3. UPDATE / UBAH DATA
  // =====================================================

  Future<void> updateStatusIuran(String iuranDocId) async {
    try {
      await _db.collection('iuran').doc(iuranDocId).update({
        'status': 'Lunas',
        'tanggal_bayar': Timestamp.now(),
      });
    } catch (e) {
      print("Error update iuran: $e");
    }
  }

  Future<void> updateUserProfile(
      String userId, String namaBaru, String blokBaru) async {
    try {
      await _db.collection('users').doc(userId).update({
        'nama_lengkap': namaBaru,
        'blok': blokBaru,
      });
    } catch (e) {
      print("Error update profil: $e");
    }
  }

  Future<void> updateFotoProfil(String userId, String urlFoto) async {
    try {
      await _db.collection('users').doc(userId).update({
        'foto_profil': urlFoto,
      });
    } catch (e) {
      print("Error update foto profil: $e");
    }
  }

  Future<void> updatePengumuman(
      String pengumumanDocId, String judul, String isi) async {
    try {
      await _db.collection('pengumuman').doc(pengumumanDocId).update({
        'judul': judul,
        'isi': isi,
        'diperbarui': Timestamp.now(),
      });
    } catch (e) {
      print("Error update pengumuman: $e");
    }
  }

  // =====================================================
  // 4. DELETE / HAPUS DATA
  // =====================================================

  Future<void> hapusPengumuman(String pengumumanDocId) async {
    try {
      await _db.collection('pengumuman').doc(pengumumanDocId).delete();
    } catch (e) {
      print("Error menghapus pengumuman: $e");
    }
  }

  Future<void> hapusPesanChat(String chatDocId) async {
    try {
      await _db.collection('chat_forum').doc(chatDocId).delete();
    } catch (e) {
      print("Error menghapus pesan chat: $e");
    }
  }

  Future<void> hapusUser(String userId) async {
    try {
      await _db.collection('users').doc(userId).delete();
    } catch (e) {
      print("Error menghapus user: $e");
    }
  }

  // =====================================================
  // 5. CHAT / FORUM DISKUSI
  // =====================================================

  Future<void> kirimPesanForum(String userId, String nama, String teks) async {
    try {
      await _db.collection('chat_forum').add({
        'userId': userId,
        'nama': nama,
        'teks': teks,
        'createdAt': Timestamp.now(),
      });
    } catch (e) {
      print("Error kirim pesan forum: $e");
    }
  }

  Stream<QuerySnapshot> getStreamForumDiskusi() {
    return _db
        .collection('chat_forum')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();
  }

  // =====================================================
  // 6. PENGUMUMAN RT/RW
  // =====================================================

  Future<void> tambahPengumumanRT(
      String judul, String isi, String dibuatOleh) async {
    try {
      await _db.collection('pengumuman').add({
        'judul': judul,
        'isi': isi,
        'dibuatOleh': dibuatOleh,
        'tanggal': Timestamp.now(),
      });
    } catch (e) {
      print("Error tambah pengumuman: $e");
    }
  }

  Future<QuerySnapshot?> getSemuaPengumumanRT() async {
    try {
      return await _db
          .collection('pengumuman')
          .orderBy('tanggal', descending: true)
          .get();
    } catch (e) {
      print("Error ambil pengumuman: $e");
      return null;
    }
  }

  // =====================================================
  // 7. LAPORAN WARGA (BARU DAN LENGKAP)
  // =====================================================

  /// Buat laporan baru
  Future<DocumentReference?> tambahLaporan({
    required String userId,
    required String judul,
    required String isi,
    String? alamat,
    double? lat,
    double? lng,
    List<String>? fotoUrls,
  }) async {
    try {
      final docRef = await _db.collection('laporan').add({
        'judul': judul,
        'isi': isi,
        'tanggal': Timestamp.now(),
        'status': 'Terkirim',
        'userId': userId,
        'alamat': alamat ?? '',
        'lat': lat,
        'lng': lng,
        'fotoUrls': fotoUrls ?? [],
        'komentarCount': 0,
      });
      return docRef;
    } catch (e) {
      print("Error tambah laporan: $e");
      return null;
    }
  }

  /// Tambah komentar ke laporan tertentu
  Future<void> tambahKomentarLaporan({
    required String laporanId,
    required String userId,
    required String nama,
    required String isi,
  }) async {
    try {
      await _db
          .collection('laporan')
          .doc(laporanId)
          .collection('komentar')
          .add({
        'isi': isi,
        'userId': userId,
        'nama': nama,
        'tanggal': Timestamp.now(),
      });

      await _db.collection('laporan').doc(laporanId).update({
        'komentarCount': FieldValue.increment(1),
      });
    } catch (e) {
      print("Error tambah komentar laporan: $e");
    }
  }

  /// Update status laporan (misal admin ubah dari Terkirim → Diproses/Selesai)
  Future<void> updateStatusLaporan(String laporanId, String statusBaru) async {
    try {
      await _db.collection('laporan').doc(laporanId).update({
        'status': statusBaru,
      });
    } catch (e) {
      print("Error update status laporan: $e");
    }
  }

  /// Edit isi laporan (kalau masih Terkirim)
  Future<void> updateLaporan({
    required String laporanId,
    required String judul,
    required String isi,
    String? alamat,
    List<String>? fotoUrls,
  }) async {
    try {
      await _db.collection('laporan').doc(laporanId).update({
        'judul': judul,
        'isi': isi,
        'alamat': alamat,
        if (fotoUrls != null) 'fotoUrls': fotoUrls,
      });
    } catch (e) {
      print("Error update laporan: $e");
    }
  }

  /// Hapus laporan (hanya jika status masih Terkirim)
  Future<void> hapusLaporan(String laporanId) async {
    try {
      await _db.collection('laporan').doc(laporanId).delete();
    } catch (e) {
      print("Error hapus laporan: $e");
    }
  }

  /// Ambil stream semua laporan (real-time)
  Stream<QuerySnapshot> getStreamSemuaLaporan() {
    return _db
        .collection('laporan')
        .orderBy('tanggal', descending: true)
        .snapshots();
  }

  /// Ambil stream laporan milik user tertentu
  Stream<QuerySnapshot> getStreamLaporanByUser(String userId) {
    return _db
        .collection('laporan')
        .where('userId', isEqualTo: userId)
        .orderBy('tanggal', descending: true)
        .snapshots();
  }

  /// Ambil subcollection komentar laporan
  Stream<QuerySnapshot> getStreamKomentar(String laporanId) {
    return _db
        .collection('laporan')
        .doc(laporanId)
        .collection('komentar')
        .orderBy('tanggal', descending: false)
        .snapshots();
  }

  // =====================================================
  // 8. IURAN / PEMBAYARAN
  // =====================================================

  Future<void> updateIuranSetelahBayar(
      String iuranDocId, String metodeBayar) async {
    try {
      await _db.collection('iuran').doc(iuranDocId).update({
        'status': 'Lunas',
        'metode_bayar': metodeBayar,
        'tanggal_bayar': Timestamp.now(),
      });
    } catch (e) {
      print("Error update iuran setelah bayar: $e");
    }
  }

  Future<QuerySnapshot?> getSemuaIuran() async {
    try {
      return await _db
          .collection('iuran')
          .orderBy('tahun', descending: true)
          .orderBy('bulan', descending: true)
          .get();
    } catch (e) {
      print("Error ambil semua iuran: $e");
      return null;
    }
  }
}
