import 'package:flutter/material.dart';
import 'package:driver_app/localization/app_localizations.dart';
import '../brand_colors.dart';

class LoadingDialog extends StatelessWidget {
  const LoadingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: Colors.transparent,
      child: Semantics(
        label: context.tr('loading'),
        child: const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(SaberPalette.goldAccent),
        ),
      ),
    );
  }
}
