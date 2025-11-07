import 'dart:io';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';
import 'package:tiara_fin/core/widgets/glass_back_button.dart';

import 'package:tiara_fin/core/services/database_service.dart';
import 'package:tiara_fin/core/services/cloudinary_service.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key, this.isTab = false, this.isAdmin = false});
  final bool isTab;
  final bool isAdmin;

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  final _auth = FirebaseAuth.instance;
  final _picker = ImagePicker();
  final _db = DatabaseService();

  String _filterStatus = 'Semua';
  String? _lastShownStatusDocId;

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Silakan login ulang.')),
      );
    }

    final Stream<QuerySnapshot> stream = (_filterStatus == 'Semua')
        ? _db.getStreamSemuaLaporan()
        : FirebaseFirestore.instance
            .collection('laporan')
            .where('status', isEqualTo: _filterStatus)
            .orderBy('tanggal', descending: true)
            .snapshots();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 16),
                  // Filter status
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      borderRadius: BorderRadius.circular(16),
                      child: Material(
                        color: Colors.transparent,
                        child: Row(
                          children: [
                            const Icon(Icons.filter_alt_outlined,
                                color: kTextSecondary, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _filterStatus,
                                  isDense: true,
                                  dropdownColor: Colors.black87,
                                  style: const TextStyle(color: Colors.white),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'Semua', child: Text('Semua')),
                                    DropdownMenuItem(
                                        value: 'Terkirim',
                                        child: Text('Terkirim')),
                                    DropdownMenuItem(
                                        value: 'Diterima',
                                        child: Text('Diterima')),
                                    DropdownMenuItem(
                                        value: 'Diproses',
                                        child: Text('Diproses')),
                                    DropdownMenuItem(
                                        value: 'Selesai',
                                        child: Text('Selesai')),
                                    DropdownMenuItem(
                                        value: 'Ditolak',
                                        child: Text('Ditolak')),
                                  ],
                                  onChanged: (v) => setState(
                                      () => _filterStatus = v ?? 'Semua'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // List laporan
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: stream,
                      builder: (context, snapshot) {
                        _maybeShowRealtimeStatusChanged(context, snapshot);
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child:
                                CircularProgressIndicator(color: kBiruPastel),
                          );
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(
                            child: Text('Belum ada laporan.',
                                style: TextStyle(color: kTextPrimary)),
                          );
                        }
                        final docs = snapshot.data!.docs;
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: docs.length,
                          itemBuilder: (context, i) {
                            final data = docs[i].data() as Map<String, dynamic>;
                            final isOwner = data['userId'] == user.uid;
                            return _LaporanListTile(
                              docId: docs[i].id,
                              data: data,
                              isOwner: isOwner,
                              onOpen: () =>
                                  _openDetail(context, docs[i].id, data),
                              onEdit: () => _openForm(context,
                                  docId: docs[i].id,
                                  ownerId: data['userId'],
                                  initial: data),
                              onDelete: () => _deleteLaporan(
                                  context, docs[i].id, data['status']),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  // Tombol buat
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: GlassButton(
                        icon: Icons.add_rounded,
                        text: 'Buat Laporan',
                        onPressed: () => _openForm(context),
                      ),
                    ),
                  ),
                ],
              ),
              const Positioned(top: 16, left: 16, child: GlassBackButton()),
            ],
          ),
        ),
      ),
    );
  }

  void _maybeShowRealtimeStatusChanged(
      BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return;
    final top = snapshot.data!.docs.first;
    final data = top.data() as Map<String, dynamic>;
    final docId = top.id;
    final status = data['status']?.toString();

    if (_lastShownStatusDocId != docId && status != null) {
      _lastShownStatusDocId = docId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status laporan terbaru: $status'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
    }
  }

  // ===================== FORM (BUAT/EDIT) =====================
  Future<void> _openForm(
    BuildContext context, {
    String? docId,
    String? ownerId,
    Map<String, dynamic>? initial,
  }) async {
    final user = _auth.currentUser!;
    final isEdit = docId != null;

    if (isEdit && ownerId != user.uid) {
      _toast(context, 'Kamu tidak berhak mengubah laporan ini.');
      return;
    }
    if (isEdit && (initial?['status'] ?? 'Terkirim') != 'Terkirim') {
      _toast(context, 'Hanya laporan "Terkirim" yang bisa diubah.');
      return;
    }

    final formKey = GlobalKey<FormState>();
    final judulC = TextEditingController(text: initial?['judul'] ?? '');
    final isiC = TextEditingController(text: initial?['isi'] ?? '');
    final alamatC = TextEditingController(text: initial?['alamat'] ?? '');
    List<String> existingUrls = (initial?['fotoUrls'] is List)
        ? List<String>.from(initial!['fotoUrls'])
        : [];
    final List<XFile> newPicked = [];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.92,
          minChildSize: 0.6,
          maxChildSize: 0.98,
          builder: (context, controller) {
            return Padding(
              padding: MediaQuery.of(context).viewInsets,
              child: GlassCard(
                borderRadius: BorderRadius.circular(24),
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: formKey,
                  child: ListView(
                    controller: controller,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isEdit
                                ? Icons.edit_note_rounded
                                : Icons.note_add_rounded,
                            color: kTextSecondary,
                          ),
                          const SizedBox(width: 8),
                          Text(isEdit ? 'Ubah Laporan' : 'Buat Laporan',
                              style: Theme.of(context).textTheme.titleLarge),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: judulC,
                        decoration:
                            const InputDecoration(labelText: 'Judul Laporan'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: isiC,
                        minLines: 3,
                        maxLines: 6,
                        decoration:
                            const InputDecoration(labelText: 'Deskripsi'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: alamatC,
                        decoration: const InputDecoration(
                            labelText: 'Alamat (opsional)'),
                      ),
                      const SizedBox(height: 12),

                      // Foto
                      Text('Lampiran Foto',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          // existing URLs
                          ...existingUrls.map(
                            (url) => Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(url,
                                      width: 90, height: 90, fit: BoxFit.cover),
                                ),
                                Positioned(
                                  right: 4,
                                  top: 4,
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        existingUrls.remove(url);
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black54,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      child: const Icon(Icons.close,
                                          size: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // newly picked (local)
                          ...newPicked.map(
                            (xf) => Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(File(xf.path),
                                      width: 90, height: 90, fit: BoxFit.cover),
                                ),
                                Positioned(
                                  right: 4,
                                  top: 4,
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        newPicked.remove(xf);
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black54,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      child: const Icon(Icons.close,
                                          size: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // add button
                          InkWell(
                            onTap: () async {
                              final images = await _picker.pickMultiImage(
                                  imageQuality: 75);
                              if (images.isNotEmpty) {
                                setState(() => newPicked.addAll(images));
                              }
                            },
                            child: Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.white.withOpacity(0.08),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.2)),
                              ),
                              child: const Icon(Icons.add_a_photo_rounded),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      GlassButton(
                        text: isEdit ? 'Simpan Perubahan' : 'Kirim Laporan',
                        icon: Icons.send_rounded,
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          await _submitLaporan(
                            context,
                            docId: docId,
                            judul: judulC.text.trim(),
                            isi: isiC.text.trim(),
                            alamat: alamatC.text.trim().isEmpty
                                ? null
                                : alamatC.text.trim(),
                            existingUrls: existingUrls,
                            newPicked: newPicked,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Upload ke Cloudinary → simpan Firestore via DatabaseService
  Future<void> _submitLaporan(
    BuildContext context, {
    String? docId,
    required String judul,
    required String isi,
    String? alamat,
    required List<String> existingUrls,
    required List<XFile> newPicked,
  }) async {
    final user = _auth.currentUser!;
    try {
      // 1) upload yang baru ke Cloudinary
      final List<File> localFiles = newPicked.map((x) => File(x.path)).toList();
      final uploadedUrls = await CloudinaryService.uploadFiles(
        localFiles,
        folder: 'laporan', // opsional
      );

      // 2) gabung dengan existing
      final allUrls = <String>[...existingUrls, ...uploadedUrls];

      if (docId == null) {
        await _db.tambahLaporan(
          userId: user.uid,
          judul: judul,
          isi: isi,
          alamat: alamat,
          fotoUrls: allUrls,
        );
        _toast(context, 'Laporan terkirim.');
      } else {
        await _db.updateLaporan(
          laporanId: docId,
          judul: judul,
          isi: isi,
          alamat: alamat,
          fotoUrls: allUrls,
        );
        _toast(context, 'Perubahan disimpan.');
      }
      if (mounted) Navigator.of(context).maybePop();
    } catch (e) {
      _toast(context, 'Gagal menyimpan: $e');
    }
  }

  Future<void> _openDetail(
      BuildContext context, String docId, Map<String, dynamic> data) async {
    final user = _auth.currentUser!;
    final isOwner = data['userId'] == user.uid;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.94,
        minChildSize: 0.7,
        maxChildSize: 0.98,
        builder: (context, controller) {
          return GlassCard(
            borderRadius: BorderRadius.circular(24),
            padding: const EdgeInsets.all(16),
            child: ListView(
              controller: controller,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        data['judul'] ?? '(Tanpa judul)',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusBadge(status: data['status'] ?? 'Terkirim'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _formatTanggal(data['tanggal']),
                  style: const TextStyle(color: kTextSecondary, fontSize: 12),
                ),
                const SizedBox(height: 12),
                _FotoCarousel(
                  fotoUrls:
                      (data['fotoUrls'] as List?)?.cast<String>() ?? const [],
                ),
                const SizedBox(height: 12),
                GlassCard(
                  borderRadius: BorderRadius.circular(16),
                  child: Text(data['isi'] ?? '-',
                      style: const TextStyle(color: kTextPrimary)),
                ),
                const SizedBox(height: 12),
                if ((data['alamat'] != null &&
                    (data['alamat'] as String).isNotEmpty))
                  GlassCard(
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Lokasi',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text('${data['alamat']}',
                            style: const TextStyle(color: kTextPrimary)),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                if (isOwner && (data['status'] ?? 'Terkirim') == 'Terkirim')
                  Row(
                    children: [
                      Expanded(
                        child: GlassButton(
                          text: 'Ubah',
                          icon: Icons.edit_outlined,
                          onPressed: () {
                            Navigator.of(context).pop();
                            _openForm(context,
                                docId: docId,
                                ownerId: data['userId'],
                                initial: data);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassButton(
                          text: 'Hapus',
                          icon: Icons.delete_outline,
                          onPressed: () =>
                              _deleteLaporan(context, docId, data['status']),
                          color: Colors.red.withOpacity(0.2),
                        ),
                      ),
                    ],
                  ),
                if (widget.isAdmin) ...[
                  const SizedBox(height: 12),
                  Text('Ubah Status',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _statusAction(context, docId, 'Diterima'),
                      _statusAction(context, docId, 'Diproses'),
                      _statusAction(context, docId, 'Selesai'),
                      _statusAction(context, docId, 'Ditolak'),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Text('Komentar',
                    style: Theme.of(context).textTheme.titleMedium),
                _KomentarList(docId: docId),
                const SizedBox(height: 8),
                _KomentarInput(docId: docId),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statusAction(BuildContext context, String docId, String target) {
    return GlassButton(
      text: target,
      onPressed: () async {
        try {
          await FirebaseFirestore.instance
              .collection('laporan')
              .doc(docId)
              .update({'status': target});
          _toast(context, 'Status diubah ke $target');
          setState(() {});
        } catch (e) {
          _toast(context, 'Gagal mengubah status: $e');
        }
      },
    );
  }

  Future<void> _deleteLaporan(
      BuildContext context, String docId, String? status) async {
    if (status != 'Terkirim') {
      _toast(context, 'Hanya laporan "Terkirim" yang bisa dihapus.');
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Laporan'),
        content: const Text('Yakin ingin menghapus laporan ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );

    if (ok != true) return;

    try {
      await _db.hapusLaporan(docId);
      _toast(context, 'Laporan dihapus.');
    } catch (e) {
      _toast(context, 'Gagal menghapus: $e');
    }
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

// ================== Widgets Kecil ==================
class _LaporanListTile extends StatelessWidget {
  const _LaporanListTile({
    required this.docId,
    required this.data,
    required this.onOpen,
    required this.isOwner,
    required this.onDelete,
    required this.onEdit,
  });

  final String docId;
  final Map<String, dynamic> data;
  final VoidCallback onOpen;
  final bool isOwner;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final judul = data['judul'] ?? '(Tanpa judul)';
    final isi = data['isi'] ?? '';
    final status = data['status'] ?? 'Terkirim';
    final fotoUrls = (data['fotoUrls'] as List?)?.cast<String>() ?? const [];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: InkWell(
          onTap: onOpen,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // preview foto
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: (fotoUrls.isNotEmpty)
                    ? Image.network(fotoUrls.first,
                        width: 64, height: 64, fit: BoxFit.cover)
                    : Container(
                        width: 64,
                        height: 64,
                        color: Colors.white.withOpacity(0.06),
                        child: const Icon(Icons.photo_outlined),
                      ),
              ),
              const SizedBox(width: 12),
              // info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(judul,
                        style: const TextStyle(
                            color: kTextPrimary, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      isi.toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: kTextSecondary),
                    ),
                    const SizedBox(height: 6),
                    _StatusBadge(status: status, dense: true),
                  ],
                ),
              ),
              if (isOwner && status == 'Terkirim') ...[
                IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: onEdit),
                IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: onDelete),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, this.dense = false});
  final String status;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    switch (status) {
      case 'Terkirim':
        bg = Colors.amber.withOpacity(0.18);
        fg = Colors.amber[800]!;
        break;
      case 'Diterima':
        bg = Colors.lightGreen.withOpacity(0.18);
        fg = Colors.lightGreen[800]!;
        break;
      case 'Diproses':
        bg = Colors.blue.withOpacity(0.18);
        fg = Colors.blue[800]!;
        break;
      case 'Selesai':
        bg = Colors.green.withOpacity(0.18);
        fg = Colors.green[800]!;
        break;
      case 'Ditolak':
        bg = Colors.red.withOpacity(0.18);
        fg = Colors.red[800]!;
        break;
      default:
        bg = Colors.white.withOpacity(0.12);
        fg = Colors.white70;
    }

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: dense ? 8 : 10, vertical: dense ? 2 : 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontSize: dense ? 11 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FotoCarousel extends StatefulWidget {
  const _FotoCarousel({required this.fotoUrls});
  final List<String> fotoUrls;

  @override
  State<_FotoCarousel> createState() => _FotoCarouselState();
}

class _FotoCarouselState extends State<_FotoCarousel> {
  final _controller = PageController();
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.fotoUrls.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 200,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.fotoUrls.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => Image.network(
                widget.fotoUrls[i],
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text('${_index + 1} / ${widget.fotoUrls.length}',
            style: const TextStyle(color: kTextSecondary, fontSize: 12)),
      ],
    );
  }
}

class _KomentarList extends StatelessWidget {
  const _KomentarList({required this.docId});
  final String docId;

  @override
  Widget build(BuildContext context) {
    final col = FirebaseFirestore.instance
        .collection('laporan')
        .doc(docId)
        .collection('komentar')
        .orderBy('tanggal', descending: false);

    return StreamBuilder<QuerySnapshot>(
      stream: col.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(8.0),
            child: LinearProgressIndicator(minHeight: 2),
          );
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('Belum ada komentar.',
                style: TextStyle(color: kTextSecondary)),
          );
        }
        return Column(
          children: docs.map((d) {
            final data = d.data() as Map<String, dynamic>;
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: GlassCard(
                borderRadius: BorderRadius.circular(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.chat_bubble_outline,
                        size: 18, color: kTextSecondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data['nama'] ?? 'Pengguna',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(data['isi'] ?? '-',
                              style: const TextStyle(color: kTextPrimary)),
                          const SizedBox(height: 4),
                          Text(_formatTanggal(data['tanggal']),
                              style: const TextStyle(
                                  color: kTextSecondary, fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _KomentarInput extends StatefulWidget {
  const _KomentarInput({required this.docId});
  final String docId;

  @override
  State<_KomentarInput> createState() => _KomentarInputState();
}

class _KomentarInputState extends State<_KomentarInput> {
  final _c = TextEditingController();
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _c,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration.collapsed(
                  hintText: 'Tulis komentar...'),
            ),
          ),
          const SizedBox(width: 8),
          GlassButton(
            text: _busy ? '...' : 'Kirim',
            icon: Icons.send_rounded,
            onPressed: _busy
                ? null
                : () async {
                    await _send();
                  },
          ),
        ],
      ),
    );
  }

  Future<void> _send() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final text = _c.text.trim();
    if (text.isEmpty) return;

    setState(() => _busy = true);
    try {
      final komentarCol = FirebaseFirestore.instance
          .collection('laporan')
          .doc(widget.docId)
          .collection('komentar');

      await komentarCol.add({
        'isi': text,
        'userId': user.uid,
        'nama': user.displayName ?? 'Pengguna',
        'tanggal': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('laporan')
          .doc(widget.docId)
          .update({'komentarCount': FieldValue.increment(1)});

      _c.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal kirim: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

// ================== Util ==================
String _formatTanggal(dynamic ts) {
  if (ts == null) return '-';
  DateTime dt;
  if (ts is Timestamp) {
    dt = ts.toDate();
  } else if (ts is DateTime) {
    dt = ts;
  } else {
    return '-';
  }
  return DateFormat('EEEE, d MMM y HH:mm', 'id_ID').format(dt);
}
