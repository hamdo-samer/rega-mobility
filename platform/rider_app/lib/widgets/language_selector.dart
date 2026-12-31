import 'package:flutter/material.dart';
import 'package:rider_app/localization/app_localizations.dart';

import '../brand_colors.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({
    super.key,
    this.compact = false,
    this.showIcon = true,
  });

  final bool compact;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final buttonChild = compact
        ? Text(
            context.tr('language'),
            style: const TextStyle(color: SaberPalette.whiteText),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showIcon) ...[
                const Icon(Icons.language, color: SaberPalette.goldAccent),
                const SizedBox(width: 8),
              ],
              Text(
                context.tr('language'),
                style: const TextStyle(color: SaberPalette.whiteText),
              ),
            ],
          );

    return PopupMenuButton<Locale>(
      tooltip: context.tr('change_language'),
      onSelected: AppLocaleController.instance.setLocale,
      itemBuilder: (context) => [
        _item(context, const Locale('ar'), 'العربية', locale),
        _item(context, const Locale('tr'), 'Türkçe', locale),
        _item(context, const Locale('en'), 'English', locale),
      ],
      child: buttonChild,
    );
  }

  PopupMenuItem<Locale> _item(
    BuildContext context,
    Locale value,
    String label,
    Locale current,
  ) {
    return PopupMenuItem<Locale>(
      value: value,
      child: Row(
        children: [
          Icon(
            current.languageCode == value.languageCode
                ? Icons.radio_button_checked
                : Icons.radio_button_off,
            size: 18,
            color: current.languageCode == value.languageCode
                ? SaberPalette.goldAccent
                : SaberPalette.whiteText,
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
