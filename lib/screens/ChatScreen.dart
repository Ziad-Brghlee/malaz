import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatScreen extends StatefulWidget {
  final String lang;
  final String ownerName;
  final String currentUserId;
  final String ownerId;

  const ChatScreen({
    super.key,
    required this.lang,
    required this.ownerName,
    required this.currentUserId,
    required this.ownerId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();

  String get chatId {
    final ids = [widget.currentUserId.trim(), widget.ownerId.trim()];
    ids.removeWhere((id) => id.isEmpty || id.contains('/'));
    ids.sort();
    return ids.join("_");
  }

  Future<void> sendMessage() async {
    if (controller.text.trim().isEmpty) return;

    final text = controller.text.trim();
    controller.clear();

    final chatRef = FirebaseFirestore.instance.collection("chats").doc(chatId);

    // إنشاء الشات إذا غير موجود
    final chatDoc = await chatRef.get();
    if (!chatDoc.exists) {
      await chatRef.set({
        "participants": [widget.currentUserId, widget.ownerId],
        "lastMessage": text,
        "updatedAt": FieldValue.serverTimestamp(),
      });
    } else {
      await chatRef.update({
        "lastMessage": text,
        "updatedAt": FieldValue.serverTimestamp(),
      });
    }

    // إضافة الرسالة
    await chatRef.collection("messages").add({
      "senderId": widget.currentUserId,
      "text": text,
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.lang == "ar"
              ? "محادثة مع ${widget.ownerName}"
              : "Chat with ${widget.ownerName}",
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection("chats")
                  .doc(chatId)
                  .collection("messages")
                  .orderBy("timestamp", descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final msg = docs[index].data();
                    final isMe = msg["senderId"] == widget.currentUserId;

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.blue : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          msg["text"] ?? "",
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // صندوق الكتابة
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: widget.lang == "ar"
                          ? "اكتب رسالة..."
                          : "Type a message...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  color: Colors.blue,
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
