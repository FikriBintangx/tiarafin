import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'forum_detail_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String _selectedCategory = 'Umum';
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // Referensi koleksi Firestore
  final CollectionReference _forumCollection =
      FirebaseFirestore.instance.collection('forums');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Forum Diskusi'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Daftar forum
          StreamBuilder<QuerySnapshot>(
            stream: _forumCollection
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(color: kBiruPastel));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text(
                    'Belum ada forum diskusi.\nBuat forum baru di bawah!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kTextSecondary),
                  ),
                );
              }

              final forumDocs = snapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: forumDocs.length,
                itemBuilder: (context, index) {
                  final forum = forumDocs[index].data() as Map<String, dynamic>;
                  final forumId = forumDocs[index].id;
                  final title = forum['title'] ?? 'Tanpa Judul';
                  final desc = forum['desc'] ?? '';
                  final author = forum['authorName'] ?? 'Anonim';
                  final category = forum['category'] ?? 'Umum';
                  final createdAt = forum['createdAt'] != null
                      ? (forum['createdAt'] as Timestamp).toDate()
                      : DateTime.now();

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    // ✅ FIX: Bungkus GlassCard pakai GestureDetector
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ForumDetailPage(
                              forumId: forumId,
                              forumTitle: title,
                            ),
                          ),
                        );
                      },
                      child: GlassCard(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: category == 'Umum'
                                ? kBiruPastel
                                : Colors.orangeAccent,
                            child: Icon(
                              category == 'Umum' ? Icons.forum : Icons.campaign,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            title,
                            style: const TextStyle(
                                color: kTextPrimary,
                                fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                desc,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: kTextSecondary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Oleh: $author • ${DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(createdAt)}',
                                style: const TextStyle(
                                    color: kTextSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios,
                              color: kTextSecondary, size: 18),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),

          // Tombol tambah forum (bubble)
          Positioned(
            bottom: 90,
            right: 20,
            child: FloatingActionButton(
              backgroundColor: kBiruPastel,
              onPressed: () => _showAddForumDialog(context),
              child: const Icon(Icons.add_comment_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // Dialog tambah forum baru
  void _showAddForumDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white.withOpacity(0.9),
          title: const Text('Buat Forum Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Judul Forum',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Singkat',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  items: const [
                    DropdownMenuItem(value: 'Umum', child: Text('Umum')),
                    DropdownMenuItem(
                        value: 'Pengumuman', child: Text('Pengumuman')),
                    DropdownMenuItem(
                        value: 'Jual-Beli', child: Text('Jual-Beli')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value!;
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: _createForum,
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  // Simpan forum baru ke Firestore
  Future<void> _createForum() async {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    if (title.isEmpty || desc.isEmpty || currentUser == null) return;

    await _forumCollection.add({
      'title': title,
      'desc': desc,
      'authorId': currentUser!.uid,
      'authorName': currentUser!.displayName ?? 'Anonim',
      'category': _selectedCategory,
      'createdAt': FieldValue.serverTimestamp(),
    });

    _titleController.clear();
    _descController.clear();
    Navigator.pop(context);
  }
}
