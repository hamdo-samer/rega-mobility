import 'package:flutter/material.dart';
import 'package:users_app/l10n/app_localizations.dart';

class RideRequestPanel extends StatelessWidget {
  final VoidCallback onRequestRide;

  const RideRequestPanel({super.key, required this.onRequestRide});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Positioned(
      bottom: 40,
      left: 40,
      right: 40,
      child: ElevatedButton(
        onPressed: onRequestRide,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC6A75E),
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: FittedBox(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_taxi),
              const SizedBox(width: 10),
              Text(
                "${locale.requestRide} ",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
