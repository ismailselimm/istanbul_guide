import 'package:flutter/material.dart';
import '../l10n/translation_service.dart';
import 'category_screen.dart';

class ExploreScreen extends StatelessWidget {
  ExploreScreen({Key? key}) : super(key: key);

  final List<Map<String, dynamic>> categories = [
    {
      'key': 'historical',
      'image': 'assets/images/tarihiyerler.png',
      'id': 'Tarihi Yerler'
    },
    {
      'key': 'museums',
      'image': 'assets/images/muzeler.png',
      'id': 'Müzeler'
    },
    {
      'key': 'natural',
      'image': 'assets/images/doga.png',
      'id': 'Doğa Alanları'
    },
    {
      'key': 'art',
      'image': 'assets/images/sanat.png',
      'id': 'Sanat Galerileri'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  TranslationService.tr('categories'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    itemCount: categories.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: (context, index) {
                      return kategoriKart(index, context);
                    },
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget kategoriKart(int index, BuildContext context) {
    final item = categories[index];
    final titleKey = item['key'] as String;
    final id = item['id'] as String;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryScreen(title: TranslationService.tr(titleKey),
            categoryId: id,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(item['image'], width: 80, height: 80),
            const SizedBox(height: 12),
            Text(
              TranslationService.tr(titleKey),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
