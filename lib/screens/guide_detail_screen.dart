import 'package:flutter/material.dart';
import '../l10n/translation_service.dart';
import 'chat_screen.dart';

class GuideDetailScreen extends StatelessWidget {
  final Map<String, dynamic> guide;
  final String uid;

  const GuideDetailScreen({required this.guide, Key? key, required this.uid}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languages = (guide['languages'] as List<dynamic>? ?? []).cast<String>();
    final specialties = (guide['specialties'] as List<dynamic>? ?? []).cast<String>();

    return Scaffold(
      appBar: AppBar(
        title: Text(TranslationService.tr('guideDetail')),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // 👤 Profil Kartı
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        backgroundImage: (guide['imageUrl'] != null && guide['imageUrl'].toString().isNotEmpty)
                            ? NetworkImage(guide['imageUrl'])
                            : null,
                        radius: 60,
                        backgroundColor: Colors.grey[300],
                        child: (guide['imageUrl'] == null || guide['imageUrl'].toString().isEmpty)
                            ? const Icon(Icons.person, size: 60, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        guide['name'] ?? '',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                      ),

                      // ⭐ Puan Kartı
                      Container(
                        margin: const EdgeInsets.only(top: 16),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.amber.shade200),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.star, color: Colors.amber[700], size: 32),
                                const SizedBox(width: 8),
                                Text(
                                  guide['rating']?.toStringAsFixed(1) ?? '0.0',
                                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              TranslationService.tr('guideRating'),
                              style: const TextStyle(fontSize: 14, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // 🌍 Konuşulan Diller
                if (languages.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "🌍 ${TranslationService.tr('spokenLanguages')}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: languages.map((lang) => Chip(label: Text(lang))).toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                // 🎯 Uzmanlık Alanları
                if (specialties.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "🎯 ${TranslationService.tr('expertiseAreas')}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: specialties
                        .map((spec) => Chip(
                      label: Text(spec),
                      backgroundColor: Colors.deepPurple.withOpacity(0.1),
                    ))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                // 💬 Mesaj Gönder Butonu
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          receiverId: uid,
                          receiverName: guide['name'],
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.message, color: Colors.white),
                  label: Text(
                    TranslationService.tr('sendMessage'),
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurpleAccent,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
