import 'dart:convert';
import 'package:flutter/services.dart';

class TranslationService {
  static Map<String, dynamic> _translations = {};
  static String _currentLangCode = 'tr';

  static Future<void> loadTranslations() async {
    final String data = await rootBundle.loadString('assets/lang/translations.json');
    _translations = json.decode(data);
  }

  static void changeLanguage(String langCode) {
    _currentLangCode = langCode;
  }

  static String tr(String key) {
    return _translations[_currentLangCode]?[key] ?? key;
  }

  static String get currentLang => _currentLangCode;
}
