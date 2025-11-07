import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_back_button.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';

class PengeluaranPage extends StatefulWidget {
  const PengeluaranPage({super.key});

  @override
  State<PengeluaranPage> createState() => _PengeluaranPageState();
}

class _PengeluaranPageState extends State<PengeluaranPage> {
  final _kategoriList = const ['Operasional', 'Perbaikan', 'Lainnya'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: kPageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const GlassBackButton(),
                        const SizedBox(width: 12),
                        Text('Pengeluaran',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        GlassButton(
                          text: 'Tambah',
                          icon: Icons.add_rounded,
                          onPressed: () => _openForm(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Ringkasan
                  _RingkasanPengeluaran(),

                  const SizedBox(height: 12),

                  // List
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('pengeluaran')
                          .orderBy('tanggal', descending: true)
                          .snapshots(),
                      builder: (context, snap) {
                        if (!snap.hasData) {
                          return const Center(
                            child:
                                CircularProgressIndicator(color: kBiruPastel),
                          );
                        }
                        final docs = snap.data!.docs;
                        if (docs.isEmpty) {
                          return const Center(
                            child: Text('Belum ada data pengeluaran.',
                                style: TextStyle(color: kTextPrimary)),
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: docs.length,
                          itemBuilder: (context, i) {
                            final data = docs[i].data() as Map<String, dynamic>;
                            return _ItemTile(
                              id: docs[i].id,
                              data: data,
                              onEdit: () => _openForm(context,
                                  docId: docs[i].id, initial: data),
                              onDelete: () => _delete(context, docs[i].id),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context,
      {String? docId, Map<String, dynamic>? initial}) async {
    final isEdit = docId != null;

    // controller diinisialisasi per-buka form agar selalu fresh (FIX: form reuse)
    final judulC =
        TextEditingController(text: isEdit ? (initial?['judul'] ?? '') : '');
    final jumlahC = TextEditingController(
        text: isEdit ? ((initial?['jumlah'] ?? 0).toString()) : '');
    final catatanC =
        TextEditingController(text: isEdit ? (initial?['catatan'] ?? '') : '');
    String kategori =
        isEdit ? (initial?['kategori'] ?? 'Operasional') : 'Operasional';
    DateTime tanggal = isEdit
        ? ((initial?['tanggal'] as Timestamp?)?.toDate() ?? DateTime.now())
        : DateTime.now();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.98,
          builder: (context, controller) {
            return Padding(
              padding: MediaQuery.of(context).viewInsets,
              child: GlassCard(
                borderRadius: BorderRadius.circular(20),
                padding: const EdgeInsets.all(16),
                child: ListView(
                  controller: controller,
                  children: [
                    Row(
                      children: [
                        Icon(
                            isEdit
                                ? Icons.edit_note_rounded
                                : Icons.add_box_rounded,
                            color: kTextSecondary),
                        const SizedBox(width: 8),
                        Text(isEdit ? 'Ubah Pengeluaran' : 'Tambah Pengeluaran',
                            style: Theme.of(context).textTheme.titleLarge),
                      ],
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: judulC,
                      decoration: const InputDecoration(labelText: 'Judul'),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: jumlahC,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(labelText: 'Jumlah (Rp)'),
                    ),
                    const SizedBox(height: 12),

                    // Kategori
                    DropdownButtonFormField<String>(
                      value: kategori,
                      items: _kategoriList
                          .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) => kategori = v ?? 'Operasional',
                      decoration: const InputDecoration(labelText: 'Kategori'),
                    ),
                    const SizedBox(height: 12),

                    // Tanggal
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: tanggal,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          tanggal = picked;
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Tanggal'),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(DateFormat('EEEE, d MMM y', 'id_ID')
                                .format(tanggal)),
                            const Icon(Icons.calendar_today_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: catatanC,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                          labelText: 'Catatan (opsional)'),
                    ),
                    const SizedBox(height: 16),

                    GlassButton(
                      text: isEdit ? 'Simpan Perubahan' : 'Tambah',
                      icon: Icons.save_rounded,
                      onPressed: () async {
                        final judul = judulC.text.trim();
                        final jumlah =
                            double.tryParse(jumlahC.text.trim()) ?? 0;

                        if (judul.isEmpty || jumlah <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Judul & jumlah wajib diisi!')),
                          );
                          return;
                        }

                        final payload = {
                          'judul': judul,
                          'jumlah': jumlah,
                          'kategori': kategori,
                          'tanggal': Timestamp.fromDate(tanggal),
                          'catatan': catatanC.text.trim(),
                        };

                        try {
                          if (isEdit) {
                            await FirebaseFirestore.instance
                                .collection('pengeluaran')
                                .doc(docId)
                                .update(payload);
                          } else {
                            await FirebaseFirestore.instance
                                .collection('pengeluaran')
                                .add(payload);
                          }
                          if (context.mounted) Navigator.pop(context);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Gagal menyimpan: $e')),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _delete(BuildContext context, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pengeluaran'),
        content: const Text('Yakin ingin menghapus data ini?'),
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
    if (ok == true) {
      try {
        await FirebaseFirestore.instance
            .collection('pengeluaran')
            .doc(id)
            .delete();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus: $e')),
        );
      }
    }
  }
}

class _RingkasanPengeluaran extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('pengeluaran').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const GlassCard(
              child:
                  Center(child: CircularProgressIndicator(color: kBiruPastel)));
        }
        final docs = snap.data!.docs;
        double total = 0;
        final byCat = <String, double>{};
        for (final d in docs) {
          final m = d.data() as Map<String, dynamic>;
          final j = (m['jumlah'] ?? 0).toDouble();
          final k = (m['kategori'] ?? 'Lainnya') as String;
          total += j;
          byCat[k] = (byCat[k] ?? 0) + j;
        }

        return GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ringkasan', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                'Total: ${NumberFormat.currency(locale: "id_ID", symbol: "Rp ", decimalDigits: 0).format(total)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.red[600], fontWeight: FontWeight.w800),
              ),
              const Divider(height: 24, color: kPutihBorder),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: byCat.entries.map((e) {
                  return Chip(
                    label: Text(
                      '${e.key}: ${NumberFormat.currency(locale: "id_ID", symbol: "Rp ", decimalDigits: 0).format(e.value)}',
                    ),
                    backgroundColor: Colors.white.withOpacity(0.08),
                    side: BorderSide(color: Colors.white.withOpacity(0.2)),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.id,
    required this.data,
    required this.onEdit,
    required this.onDelete,
  });

  final String id;
  final Map<String, dynamic> data;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final judul = data['judul'] ?? '(Tanpa Judul)';
    final jumlah = (data['jumlah'] ?? 0).toDouble();
    final kategori = data['kategori'] ?? '-';
    final ts = data['tanggal'] as Timestamp?;
    final tgl = ts != null
        ? DateFormat('d MMM y, HH:mm', 'id_ID').format(ts.toDate())
        : '-';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        child: Row(
          children: [
            const Icon(Icons.receipt_long_outlined, color: kBiruPastel),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul,
                      style: const TextStyle(
                          color: kTextPrimary, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    '${NumberFormat.currency(locale: "id_ID", symbol: "Rp ", decimalDigits: 0).format(jumlah)} • $kategori',
                    style: const TextStyle(color: kTextSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(tgl,
                      style:
                          const TextStyle(color: kTextSecondary, fontSize: 11)),
                ],
              ),
            ),
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
