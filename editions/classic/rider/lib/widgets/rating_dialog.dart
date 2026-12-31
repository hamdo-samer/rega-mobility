import 'package:flutter/material.dart';
import 'package:users_app/l10n/app_localizations.dart';
import 'package:firebase_database/firebase_database.dart';

class RatingDialog extends StatefulWidget {
  final String rideRequestId;
  final VoidCallback onSubmitted;

  const RatingDialog({
    super.key,
    required this.rideRequestId,
    required this.onSubmitted,
  });

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  int _rating = 0;
  bool _isSubmitting = false;

  void _submitRating(AppLocalizations locale) async {
    if (_rating == 0) return;

    setState(() {
      _isSubmitting = true;
    });

    DatabaseReference rideRef = FirebaseDatabase.instance
        .ref()
        .child("rideRequests")
        .child(widget.rideRequestId);

    await rideRef.child("rating").set(_rating);

    setState(() {
      _isSubmitting = false;
    });

    widget.onSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: const Color(0xFF0D1F22),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, color: Color(0xFFC6A75E), size: 60),
            const SizedBox(height: 16),
            Text(
              locale.rateDriver,
              style: const TextStyle(
                color: Color(0xFFC6A75E),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: const Color(0xFFC6A75E),
                    size: 36,
                  ),
                  onPressed: () {
                    setState(() {
                      _rating = index + 1;
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : () => _submitRating(locale),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC6A75E),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.black)
                    : Text(
                        locale.submitFeedback,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
