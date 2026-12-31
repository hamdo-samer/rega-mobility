import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class RequestingWidget extends StatelessWidget {
  final VoidCallback onCancel;
  const RequestingWidget({super.key, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 220,
        decoration: const BoxDecoration(
          color: Color(0xFF0D1F22),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const LinearProgressIndicator(color: Color(0xFFC6A75E)),
            const SizedBox(height: 20),
            Text(
              locale.pleaseWait,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onCancel,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(locale.cancelRide),
            ),
          ],
        ),
      ),
    );
  }
}
