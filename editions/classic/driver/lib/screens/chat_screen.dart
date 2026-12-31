import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';

class ChatScreen extends StatefulWidget {
  final String rideRequestId;
  const ChatScreen({super.key, required this.rideRequestId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _msgController = TextEditingController();

  void _sendMessage() {
    if (_msgController.text.trim().isEmpty) return;

    String currentUid = FirebaseAuth.instance.currentUser!.uid;
    DatabaseReference msgRef = FirebaseDatabase.instance.ref()
        .child("rideRequests")
        .child(widget.rideRequestId)
        .child("messages")
        .push();

    msgRef.set({
      "id": msgRef.key,
      "senderId": currentUid,
      "senderType": "driver",
      "text": _msgController.text.trim(),
      "timestamp": ServerValue.timestamp
    });

    _msgController.clear();
  }

  @override
  Widget build(BuildContext context) {
    String currentUid = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.chat, style: const TextStyle(color: Color(0xFFC6A75E))),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Color(0xFFC6A75E)),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: FirebaseDatabase.instance.ref()
                  .child("rideRequests")
                  .child(widget.rideRequestId)
                  .child("messages")
                  .onValue,
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
                  return Center(child: Text(AppLocalizations.of(context)!.no_messages, style: const TextStyle(color: Colors.white54)));
                }

                Map data = snapshot.data!.snapshot.value as Map;
                List messages = data.values.toList();
                messages.sort((a, b) => (a["timestamp"] ?? 0).compareTo(b["timestamp"] ?? 0));

                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    bool isMe = messages[index]["senderId"] == currentUid;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? const Color(0xFFC6A75E) : const Color(0xFF0D1F22),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          messages[index]["text"] ?? "",
                          style: TextStyle(color: isMe ? Colors.black : Colors.white, fontSize: 16),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            color: const Color(0xFF0D1F22),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)!.type_message,
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.black,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  backgroundColor: const Color(0xFFC6A75E),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.black),
                    onPressed: _sendMessage,
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
