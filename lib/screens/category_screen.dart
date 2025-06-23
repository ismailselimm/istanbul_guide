import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'place_detail_screen.dart';
import '../l10n/translation_service.dart'; // Çeviri servisini unutma
import 'package:translator/translator.dart';
class CategoryScreen extends StatefulWidget {
  final String title;
  final String categoryId;

  const CategoryScreen({
    required this.title,
    required this.categoryId,
    Key? key,
  }) : super(key: key);

  @override
  _CategoryScreenState createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<DocumentSnapshot>? cachedPlaces;

  @override
  Widget build(BuildContext context) {
    final placesRef = FirebaseFirestore.instance.collection('places');
    final lang = TranslationService.currentLang;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: cachedPlaces != null
          ? buildPlaceList(cachedPlaces!, lang)
          : StreamBuilder<QuerySnapshot>(
        stream: placesRef.where('category', isEqualTo: widget.categoryId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text(TranslationService.tr('noPlaces')));
          }

          List<DocumentSnapshot> places = snapshot.data!.docs;

          places.sort((a, b) {
            final aTime = (a['createdAt'] ?? Timestamp(0, 0)) as Timestamp;
            final bTime = (b['createdAt'] ?? Timestamp(0, 0)) as Timestamp;
            return bTime.compareTo(aTime);
          });

          cachedPlaces = places;
          return buildPlaceList(places, lang);
        },
      ),
    );
  }


  final GoogleTranslator translator = GoogleTranslator();

// Bu Map çevirileri cache'ler
  final Map<String, String> translationCache = {};

  Widget buildPlaceList(List<DocumentSnapshot> places, String lang) {
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: places.length,
      itemBuilder: (context, index) {
        final place = places[index];
        final data = place.data() as Map<String, dynamic>;

        final String nameOriginal = data['name_tr'] ?? '';
        final String descOriginal = data['description_tr'] ?? '';

        Future<String> translateCached(String text) async {
          final key = '$lang|$text';
          if (translationCache.containsKey(key)) {
            return translationCache[key]!;
          } else {
            final translated = await translator.translate(text, to: lang);
            translationCache[key] = translated.text;
            return translated.text;
          }
        }

        return FutureBuilder(
          future: Future.wait([
            translateCached(nameOriginal),
            translateCached(descOriginal),
          ]),
          builder: (context, AsyncSnapshot<List<String>> snapshot) {
            final isLoading = snapshot.connectionState != ConnectionState.done;
            final translatedName = isLoading ? nameOriginal : snapshot.data![0];
            final translatedDesc = isLoading ? descOriginal : snapshot.data![1];

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PlaceDetailScreen(placeId: place.id),
                  ),
                );
              },
              child: Container(
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                      child: data['imageUrls'] != null && data['imageUrls'].isNotEmpty
                          ? Image.network(
                        data['imageUrls'][0],
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            width: double.infinity,
                            height: 180,
                            alignment: Alignment.center,
                            child: CircularProgressIndicator(),
                          );
                        },
                      )
                          : Image.asset(
                        'assets/images/logo.png',
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            translatedName,
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(
                            translatedDesc,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  data['address'] ?? 'Konum bilgisi yok',
                                  style: TextStyle(color: Colors.grey[600]),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

}
