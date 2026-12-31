import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';

class SupportChatScreen extends StatefulWidget {
  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // ✅ هذه الدالة تجلب ID فريد حتى لو لم يسجل دخول (لضمان عدم تداخل الشات)
  String _getChatPath() {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) return user.uid;

    // إذا كان ضيف، يفضل استخدام Anonymous Auth أو معرف فريد للجهاز
    // حالياً سنتركها guest_ ويفضل ربطها بـ Device ID لاحقاً
    return "guest_${FirebaseAuth.instance.hashCode}";
  }

  void _sendMessage() async {
    final locale = AppLocalizations.of(context)!;
    String text = _msgController.text.trim();
    if (text.isEmpty) return;

    String myPath = _getChatPath();

    try {
      DatabaseReference msgRef = FirebaseDatabase.instance
          .ref()
          .child("support_chats")
          .child(myPath) // كل مستخدم له مجلد خاص باسمه
          .push();

      await msgRef.set({
        "senderId": myPath, // معرف المستخدم الحالي
        "text": text,
        "timestamp": ServerValue.timestamp,
        "senderType": FirebaseAuth.instance.currentUser != null
            ? "driver"
            : "guest",
      });

      _msgController.clear();
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(locale.err_send_failed)));
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    String myPath = _getChatPath();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          locale.live_chat,
          style: const TextStyle(color: Color(0xFFC6A75E)),
        ),
        backgroundColor: const Color(0xFF0D1F22),
        iconTheme: const IconThemeData(color: Color(0xFFC6A75E)),
      ),
      body: Column(
        children: [
          Expanded(
            child:
                // استبدل الجزء الخاص بالـ StreamBuilder بهذا الكود المحسن:
                StreamBuilder(
                  stream: FirebaseDatabase.instance
                      .ref()
                      .child("support_chats")
                      .child(myPath)
                      .onValue,
                  builder: (context, snapshot) {
                    if (snapshot.hasData &&
                        snapshot.data!.snapshot.value != null) {
                      final dynamic rawData = snapshot.data!.snapshot.value;
                      if (rawData is! Map) return const SizedBox();

                      List<Map<dynamic, dynamic>> messagesList = [];

                      rawData.forEach((key, value) {
                        if (value is Map) {
                          messagesList.add(Map<dynamic, dynamic>.from(value));
                        }
                      });

                      // ✅ الترتيب حسب الوقت (تصاعدي): الأقدم فوق والأحدث تحت
                      messagesList.sort((a, b) {
                        int t1 = a["timestamp"] is int ? a["timestamp"] : 0;
                        int t2 = b["timestamp"] is int ? b["timestamp"] : 0;
                        return t1.compareTo(t2);
                      });

                      // ✅ تحريك الشاشة للأسفل فور ظهور رسالة جديدة
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (_scrollController.hasClients) {
                          _scrollController.jumpTo(
                            _scrollController.position.maxScrollExtent,
                          );
                        }
                      });

                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(15),
                        itemCount: messagesList.length,
                        itemBuilder: (context, index) {
                          final msg = messagesList[index];
                          // ✅ تمييز السائق عن الإدارة
                          bool isMe = msg["senderId"].toString() == myPath;

                          return _buildBubble(
                            msg["text"]?.toString() ?? "",
                            isMe,
                          );
                        },
                      );
                    }
                    return Center(
                      child: Text(
                        locale.no_messages,
                        style: const TextStyle(color: Colors.white24),
                      ),
                    );
                  },
                ),
          ),
          _buildInput(locale),
        ],
      ),
    );
  }

  Widget _buildBubble(String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFC6A75E) : const Color(0xFF1A3A3E),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(isMe ? 15 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 15),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isMe ? Colors.black : Colors.white,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildInput(AppLocalizations locale) {
    return Container(
      padding: const EdgeInsets.all(10),
      color: const Color(0xFF0D1F22),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _msgController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: locale.type_message,
                  hintStyle: const TextStyle(color: Colors.white24),
                  border: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send, color: Color(0xFFC6A75E)),
              onPressed: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}
