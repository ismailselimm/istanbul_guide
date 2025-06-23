import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../l10n/translation_service.dart';
import 'guide_detail_screen.dart';

class GuidesScreen extends StatefulWidget {
  const GuidesScreen({Key? key}) : super(key: key);

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  final Map<String, String> availableLanguages = {
    'tr': 'Türkçe',
    'en': 'İngilizce',
    'fr': 'Fransızca',
    'de': 'Almanca',
    'es': 'İspanyolca',
    'it': 'İtalyanca',
    'ar': 'Arapça',
    'fa': 'Farsça',
    'ru': 'Rusça',
    'zh': 'Çince',
    'ja': 'Japonca',
    'ko': 'Korece',
    'el': 'Yunanca',
    'pt': 'Portekizce',
    'hi': 'Hintçe',
    'bg': 'Bulgarca',
    'pl': 'Lehçe',
    'hu': 'Macarca',
    'uk': 'Ukraynaca',
    'sv': 'İsveççe',
    'no': 'Norveççe',
  };
  List<String> selectedLanguages = [];

  void _openLanguageFilter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final tempSelected = List<String>.from(selectedLanguages);
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.65, // Ekranın %65'i kadar açılacak
                  ),
                  child: Column(
                    children: [
                      Text(
                        TranslationService.tr('language_filter'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView(
                          shrinkWrap: true,
                          children: availableLanguages.entries.map((entry) {
                            return CheckboxListTile(
                              title: Text(entry.value),
                              value: tempSelected.contains(entry.value),
                              onChanged: (val) {
                                setModalState(() {
                                  val!
                                      ? tempSelected.add(entry.value)
                                      : tempSelected.remove(entry.value);
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectedLanguages = tempSelected;
                          });
                          Navigator.pop(context);
                        },
                        child: Text(TranslationService.tr('Uygula')),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }



  bool guideMatchesLanguages(List<dynamic> guideLangs) {
    return selectedLanguages.any((lang) => guideLangs.contains(lang));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          TranslationService.tr('guides'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _openLanguageFilter,
            tooltip: TranslationService.tr('language_filter'),
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('guides').where('isApproved', isEqualTo: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allGuides = snapshot.data!.docs;
          final filteredGuides = selectedLanguages.isEmpty
              ? allGuides
              : allGuides.where((doc) {
            final langs = List<String>.from(doc['languages']);
            return guideMatchesLanguages(langs);
          }).toList();

          if (filteredGuides.isEmpty) {
            return Center(
              child: Text('Rehber bulunamadı'),
            );
          }

          return ListView.builder(
            itemCount: filteredGuides.length,
            itemBuilder: (context, index) {
              final guide = filteredGuides[index];

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GuideDetailScreen(
                        guide: guide.data() as Map<String, dynamic>,
                        uid: guide.id,
                      ),
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundImage: NetworkImage(guide['imageUrl']),
                          radius: 35,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                guide['name'],
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${TranslationService.tr('languages')}: ${guide['languages']}',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              Text(
                                '${TranslationService.tr('specialties')}: ${(guide['specialties'] as List<dynamic>).join(', ')}',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.amber, size: 18),
                                  const SizedBox(width: 4),
                                  Text(
                                    guide['rating'].toString(),
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 20, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}