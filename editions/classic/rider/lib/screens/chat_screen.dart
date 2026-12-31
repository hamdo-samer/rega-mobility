import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:users_app/l10n/app_localizations.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.rideRequestId});

  final String rideRequestId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late final DatabaseReference _rideRequestRef;
  late final DatabaseReference _chatRef;
  late final String _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = FirebaseAuth.instance.currentUser!.uid;
    _rideRequestRef = FirebaseDatabase.instance
        .ref()
        .child("rideRequests")
        .child(widget.rideRequestId);
    // توجيه مستمع الدردشة إلى المسار الفرعي للرسائل المرتبط بهذه الرحلة بالذات
    _chatRef = _rideRequestRef.child("messages");
  }

  // رفع رسالة نصية جديدة للفايربيس مختومة بتوقيت السيرفر الرسمي
  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final messageRef = _chatRef.push();
    await messageRef.set({
      "id": messageRef.key,
      "senderId": _currentUserId,
      "senderType": "rider",
      "text": text,
      "timestamp": ServerValue.timestamp,
    });

    _messageController.clear();

    await Future.delayed(const Duration(milliseconds: 100));
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  // واجهة الدفع (Bottom Sheet)، تنبثق عند النقر على أيقونة المحفظة العلوية
  // لإتمام دفع الأجرة في نهاية الرحلة إما نقداً أو من المحفظة
  Future<void> _showPaymentSheet(AppLocalizations locale) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0D1F22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.payments, color: Color(0xFFC6A75E)),
                  const SizedBox(width: 8),
                  Text(
                    locale.paymentTitle,
                    style: const TextStyle(
                      color: Color(0xFFC6A75E),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildPaymentOption(
                icon: Icons.money,
                label: locale.paymentCash,
                onTap: () => _simulatePayment(locale, "cash"),
              ),
              _buildPaymentOption(
                icon: Icons.account_balance_wallet,
                label: locale.paymentWallet,
                onTap: () => _simulatePayment(locale, "wallet"),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: const Color(0xFFC6A75E)),
        title: Text(label, style: const TextStyle(color: Colors.white)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: const Color(0xFFC6A75E).withOpacity(0.3)),
        ),
      ),
    );
  }

  Future<void> _simulatePayment(AppLocalizations locale, String method) async {
    Navigator.of(context).pop();

    await _rideRequestRef.child("payment").set({
      "method": method,
      "status": "processing",
      "updatedAt": ServerValue.timestamp,
    });

    await Future.delayed(const Duration(seconds: 1));

    await _rideRequestRef.child("payment").update({"status": "success"});

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF0D1F22),
        content: Text(
          locale.paymentSuccess,
          style: const TextStyle(color: Color(0xFFC6A75E)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1F22),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1F22),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFC6A75E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          locale.tripChatTitle,
          style: const TextStyle(
            color: Color(0xFFC6A75E),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.payments_outlined, color: Color(0xFFC6A75E)),
            onPressed: () => _showPaymentSheet(locale),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            // StreamBuilder يتابع عقدة الرسائل لطباعتها فورياً على الشاشة
            child: StreamBuilder<DatabaseEvent>(
              stream: _chatRef.orderByChild("timestamp").onValue,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFFC6A75E)),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.snapshot.value == null) {
                  return const Center(child: Text(""));
                }

                final value =
                    snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                final messages =
                    value.values
                        .map<Map<dynamic, dynamic>>(
                          (e) => e as Map<dynamic, dynamic>,
                        )
                        .toList()
                      ..sort(
                        (a, b) => (a["timestamp"] ?? 0).compareTo(
                          b["timestamp"] ?? 0,
                        ),
                      );

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMine = msg["senderId"] == _currentUserId;
                    final text = msg["text"] as String? ?? "";

                    return Align(
                      alignment: isMine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: isMine
                              ? const Color(0xFFC6A75E)
                              : Colors.grey[800], 
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: isMine
                                ? const Radius.circular(16)
                                : const Radius.circular(0),
                            bottomRight: isMine
                                ? const Radius.circular(0)
                                : const Radius.circular(16),
                          ),
                        ),
                        child: Text(
                          text,
                          style: TextStyle(
                            color: isMine ? Colors.black : Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const Divider(height: 1, color: Colors.white12),
          SafeArea(
            child: Container(
              color: const Color(0xFF0D1F22),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: locale.typeMessage,
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.3),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: const Color(0xFFC6A75E).withOpacity(0.4),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                            color: Color(0xFFC6A75E),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFC6A75E),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.black),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
