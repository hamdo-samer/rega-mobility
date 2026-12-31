import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart'; // تأكد من الاستيراد

class DriverInfoPanel extends StatelessWidget {
  final Map driverData;
  final VoidCallback onChat;
  final VoidCallback onCall;
  final VoidCallback onConfirmPayment;

  const DriverInfoPanel({
    super.key,
    required this.driverData,
    required this.onChat,
    required this.onCall,
    required this.onConfirmPayment,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!; // تفعيل اللغات هنا
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF0D1F22),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFC6A75E),
                  child: Icon(Icons.person, color: Colors.black),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driverData['name'] ?? "Driver",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      driverData['car_model'] ?? "",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: onCall,
                  icon: const Icon(
                    Icons.phone,
                    color: Color(0xFFC6A75E),
                    size: 30,
                  ),
                ),
                IconButton(
                  onPressed: onChat,
                  icon: const Icon(
                    Icons.chat,
                    color: Color(0xFFC6A75E),
                    size: 30,
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.white10, height: 30),
            ElevatedButton(
              onPressed: onConfirmPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: Text(locale.confirmPayment), // استخدام الترجمة
            ),
          ],
        ),
      ),
    );
  }
}
