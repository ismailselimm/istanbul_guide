import 'package:flutter/material.dart';
import 'package:istanbul_guide/l10n/translation_service.dart';
import 'package:istanbul_guide/screens/main_menu.dart';

class LanguageSelectionScreen extends StatefulWidget {
  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  final Map<String, String> languages = {
    'tr': 'Türkçe',
    'en': 'English',
    'fr': 'Français',
    'de': 'Deutsch',
    'es': 'Español',
    'it': 'Italiano',
    'ar': 'العربية',
    'fa': 'فارسی',
    'ru': 'Русский',
    'zh': '中文',
    'ja': '日本語',
    'ko': '한국어',
    'el': 'Ελληνικά',
    'pt': 'Português',
    'hi': 'हिन्दी',
    'bg': 'Български',
    'pl': 'Polski',
    'hu': 'Magyar',
    'uk': 'Українська',
    'sv': 'Svenska',
    'no': 'Norsk',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(TranslationService.tr('languageSelection'), style: TextStyle(fontSize: 22)),
        centerTitle: true,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF2F4F8),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.5,
          children: languages.entries.map((entry) {
            return ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () {
                // seçilen dili ayarla (örnek olarak print ediyoruz)
                setState(() {
                  TranslationService.changeLanguage(entry.key);
                });
                print('Dil seçildi: ${entry.key}');
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>MainMenu()));
              },
              child: Text(
                entry.value,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
