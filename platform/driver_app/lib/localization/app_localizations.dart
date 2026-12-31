import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;
  late final Map<String, dynamic> _strings;

  static const supportedLocales = [Locale('ar'), Locale('tr'), Locale('en')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static Locale resolveLocale(Locale? deviceLocale) {
    final languageCode = deviceLocale?.languageCode.toLowerCase();
    if (languageCode == 'ar') return const Locale('ar');
    if (languageCode == 'tr') return const Locale('tr');
    return const Locale('en');
  }

  Future<void> load() async {
    final jsonString = await rootBundle.loadString(
      'assets/translations/${locale.languageCode}.json',
    );
    _strings = jsonDecode(jsonString) as Map<String, dynamic>;
  }

  String t(String key, {Map<String, String>? args}) {
    var value = _strings[key]?.toString() ?? key;
    args?.forEach((name, replacement) {
      value = value.replaceAll('{$name}', replacement);
    });
    return value;
  }
}

class AppLocaleController extends ChangeNotifier {
  static const _storageKey = 'selected_locale';

  AppLocaleController._();

  static final instance = AppLocaleController._();

  Locale? _locale;
  Locale? get locale => _locale;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString(_storageKey);
    if (savedLocale != null && savedLocale.isNotEmpty) {
      _locale = Locale(savedLocale);
    }
  }

  Future<void> setLocale(Locale locale) async {
    _locale = AppLocalizations.resolveLocale(locale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, _locale!.languageCode);
    notifyListeners();
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (supported) => supported.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final resolved = AppLocalizations.resolveLocale(locale);
    final localizations = AppLocalizations(resolved);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension LocalizationBuildContext on BuildContext {
  String tr(String key, {Map<String, String>? args}) {
    return AppLocalizations.of(this).t(key, args: args);
  }
}
