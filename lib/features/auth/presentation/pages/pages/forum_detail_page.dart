import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/widgets/glass_button.dart';

class ForumDetailPage extends StatefulWidget {
  final String forumId;
  final String forumTitle;

  const ForumDetailPage({
    super.key,
    required this.forumId,
    required this.forumTitle,
  });

  @override
  State<ForumDetailPage> createState() => _ForumDetailPageState();
}

class _ForumDetailPageState extends State<ForumDetailPage> {
  final TextEditingController _messageController = TextEditingController();
  final User? currentUser = FirebaseAuth.instance.currentUser;
  bool _isSending = false;

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || currentUser == null) return;
    setState(() => _isSending = true);

    await FirebaseFirestore.instance
        .collection('chat_forum_list')
        .doc(widget.forumId)
        .collection('messages')
        .add({
      'text': _messageController.text.trim(),
      'userId': currentUser!.uid,
      'userName': currentUser!.displayName ?? 'Warga',
      'createdAt': FieldValue.serverTimestamp(),
    });

    _messageController.clear();
    setState(() => _isSending = false);
  }

  Future<void> _deleteMessage(String messageId) async {
    await FirebaseFirestore.instance
        .collection('chat_forum_list')
        .doc(widget.forumId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: kPageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(widget.forumTitle),
        ),
        body: SafeArea(
          child: Column(
            children: [
              // --- LIST PESAN ---
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('chat_forum_list')
                      .doc(widget.forumId)
                      .collection('messages')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: kBiruPastel),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text('Belum ada pesan.',
                            style: TextStyle(color: kTextPrimary)),
                      );
                    }

                    final messages = snapshot.data!.docs;

                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(12),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg =
                            messages[index].data() as Map<String, dynamic>;
                        final isMe = msg['userId'] == currentUser?.uid;

                        final time = msg['createdAt'] != null
                            ? DateFormat('HH:mm').format(
                                (msg['createdAt'] as Timestamp).toDate(),
                              )
                            : '--:--';

                        return GestureDetector(
                          onLongPress: isMe
                              ? () async {
                                  final confirm = await showDialog(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      backgroundColor:
                                          kPutihTransparan.withOpacity(0.9),
                                      title: const Text('Hapus Pesan'),
                                      content: const Text(
                                          'Yakin ingin menghapus pesan ini?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, false),
                                          child: const Text('Batal'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, true),
                                          child: const Text('Hapus'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirm == true) {
                                    await _deleteMessage(messages[index].id);
                                  }
                                }
                              : null,
                          child: Align(
                            alignment: isMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 4.0),
                              child: GlassCard(
                                color: isMe
                                    ? kBiruPastel.withOpacity(0.3)
                                    : kPutihTransparan,
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      msg['userName'] ?? 'Warga',
                                      style: TextStyle(
                                        color:
                                            isMe ? Colors.black : kTextPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      msg['text'] ?? '',
                                      style: TextStyle(
                                        color:
                                            isMe ? Colors.black : kTextPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: Text(
                                        time,
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // --- INPUT AREA ---
              GlassCard(
                color: kPutihTransparan.withOpacity(0.3),
                borderRadius: 20,
                margin: const EdgeInsets.all(10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        style: const TextStyle(color: kTextPrimary),
                        decoration: const InputDecoration(
                          hintText: "Ketik pesan...",
                          hintStyle: TextStyle(color: kTextSecondary),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GlassButton(
                      text: "", // tombol kirim, teks dikosongkan
                      icon: _isSending
                          ? Icons.hourglass_empty
                          : Icons.send_rounded,
                      onPressed: _isSending ? () {} : _sendMessage,
                      color: kBiruPastel.withOpacity(0.3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
