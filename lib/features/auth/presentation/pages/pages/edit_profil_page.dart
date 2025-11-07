import 'dart:io';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:go_router/go_router.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';

class EditProfilPage extends StatefulWidget {
  const EditProfilPage({super.key});

  @override
  State<EditProfilPage> createState() => _EditProfilPageState();
}

class _EditProfilPageState extends State<EditProfilPage> {
  final user = FirebaseAuth.instance.currentUser;
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _noHpController = TextEditingController();
  final _blokController = TextEditingController();
  File? _imageFile;
  bool _loading = false;
  String? fotoUrl;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    if (user == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();
    final data = doc.data();
    if (data != null) {
      _namaController.text = data['nama_lengkap'] ?? '';
      _noHpController.text = data['no_hp'] ?? '';
      _blokController.text = data['blok'] ?? '';
      fotoUrl = data['foto_profil'];
      setState(() {});
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<String?> _uploadToCloudinary(File file) async {
    final uri = Uri.parse("<CLOUDINARY_UPLOAD_URL>");
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = 'ml_default'
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final response = await request.send();
    if (response.statusCode == 200) {
      final res = await http.Response.fromStream(response);
      final url = RegExp(r'"secure_url":"(.*?)"')
          .firstMatch(res.body)
          ?.group(1)
          ?.replaceAll(r'\/', '/');
      return url;
    }
    return null;
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      String? newUrl = fotoUrl;
      if (_imageFile != null) {
        newUrl = await _uploadToCloudinary(_imageFile!);
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .update({
        'nama_lengkap': _namaController.text.trim(),
        'no_hp': _noHpController.text.trim(),
        'blok': _blokController.text.trim(),
        if (newUrl != null) 'foto_profil': newUrl,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Profil berhasil diperbarui!'),
        ));
        context.pop();
      }
    } catch (e) {
      debugPrint("Gagal update profil: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const SizedBox(height: 70),
                      Center(
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 55,
                              backgroundColor: kBiruPastel.withOpacity(0.2),
                              backgroundImage: _imageFile != null
                                  ? FileImage(_imageFile!)
                                  : (fotoUrl != null && fotoUrl!.isNotEmpty)
                                      ? NetworkImage(fotoUrl!)
                                      : null as ImageProvider?,
                              child: (fotoUrl == null || fotoUrl!.isEmpty) &&
                                      _imageFile == null
                                  ? const Icon(Icons.person,
                                      color: kBiruPastel, size: 55)
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: kBiruPastel,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.camera_alt,
                                      color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _namaController,
                              decoration: const InputDecoration(
                                labelText: 'Nama Lengkap',
                                border: InputBorder.none,
                              ),
                              validator: (v) =>
                                  v!.isEmpty ? 'Nama tidak boleh kosong' : null,
                            ),
                            const Divider(color: kPutihBorder),
                            TextFormField(
                              controller: _blokController,
                              decoration: const InputDecoration(
                                labelText: 'Blok Rumah',
                                border: InputBorder.none,
                              ),
                              validator: (v) =>
                                  v!.isEmpty ? 'Blok wajib diisi' : null,
                            ),
                            const Divider(color: kPutihBorder),
                            TextFormField(
                              controller: _noHpController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Nomor HP',
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      GlassButton(
                        text: _loading ? 'Menyimpan...' : 'Simpan Perubahan',
                        icon: Icons.save_rounded,
                        onPressed: _loading ? null : _saveChanges,
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),

              // Floating Back Button
              Positioned(
                top: 16,
                left: 16,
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
            ],
          ),
        ),
      ),
    );
  }
}
