import 'package:flutter/material.dart';
import 'package:rider_app/localization/app_localizations.dart';
import '../brand_colors.dart';

class TripPaymentDialog extends StatefulWidget {
  final String totalFareAmount, carTypeChecker, rideId;
  const TripPaymentDialog({
    super.key,
    required this.totalFareAmount,
    required this.carTypeChecker,
    required this.rideId,
  });

  @override
  State<TripPaymentDialog> createState() => _TripPaymentDialogState();
}

class _TripPaymentDialogState extends State<TripPaymentDialog> {
  bool loading = false;

  Future<void> confirmManualPayment() async {
    setState(() => loading = true);
    if (!mounted) {
      return;
    }
    Navigator.pop(context, "paid");
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      backgroundColor: SaberPalette.goldAccent.withValues(alpha: 0.52),
      child: Container(
        margin: const EdgeInsets.all(5.0),
        width: double.infinity,
        decoration: BoxDecoration(
          color: SaberPalette.cardGrey,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 21),

            Text(
              context.tr(
                'trip_invoice',
                args: {'carType': widget.carTypeChecker},
              ),
              style: const TextStyle(
                color: SaberPalette.goldAccent,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 21),

            Divider(
              height: 1.5,
              color: SaberPalette.goldAccent.withValues(alpha: 0.38),
              thickness: 1.0,
            ),

            const SizedBox(height: 16),

            Text(
              "\$ ${widget.totalFareAmount}",
              style: const TextStyle(
                color: SaberPalette.goldAccent,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                context.tr(
                  'fare_charge_message',
                  args: {
                    'carType': widget.carTypeChecker,
                    'amount': '\$ ${widget.totalFareAmount}',
                  },
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SaberPalette.whiteText,
                  fontSize: 16,
                ),
              ),
            ),

            const SizedBox(height: 31),

            ElevatedButton(
              onPressed: loading ? null : confirmManualPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: SaberPalette.goldAccent,
                foregroundColor: Colors.black,
                side: BorderSide(
                  color: SaberPalette.goldAccent.withValues(alpha: 0.8),
                  width: 1.0,
                ),
              ),
              child: Text(
                loading
                    ? context.tr('loading')
                    : context.tr('confirm_manual_payment').toUpperCase(),
                style: const TextStyle(color: Colors.black, fontSize: 16),
              ),
            ),

            const SizedBox(height: 41),
          ],
        ),
      ),
    );
  }
}
