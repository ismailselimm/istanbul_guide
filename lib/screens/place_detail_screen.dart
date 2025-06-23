import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:translator/translator.dart';
import '../l10n/translation_service.dart';

final GoogleTranslator translator = GoogleTranslator();
final Map<String, String> translationCache = {};

class PlaceDetailScreen extends StatefulWidget {
  final String placeId;

  const PlaceDetailScreen({required this.placeId, Key? key}) : super(key: key);

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  LatLng? location;
  GoogleMapController? mapController;
  late PageController _pageController;
  int _currentPage = 0;

  Map<String, dynamic>? placeData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadPlace();
  }

  void _loadPlace() async {
    final doc = await FirebaseFirestore.instance
        .collection('places')
        .doc(widget.placeId)
        .get();

    if (doc.exists) {
      placeData = doc.data() as Map<String, dynamic>;
      final address = placeData!['address'] ?? '';
      if (address.isNotEmpty) {
        _loadLocation(address);
      }
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _loadLocation(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty && mounted) {
        setState(() {
          location = LatLng(locations[0].latitude, locations[0].longitude);
        });
      }
    } catch (e) {
      print('Konum alınamadı: $e');
    }
  }

  void _openGoogleMaps(LatLng loc) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${loc.latitude},${loc.longitude}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google Haritalar açılamadı.')),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || placeData == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(TranslationService.tr('placeDetail')),
          centerTitle: true,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final List imageUrls = placeData!['imageUrls'] ?? [];
    final String nameTr = placeData!['name_tr'] ?? TranslationService.tr('unnamedPlace');
    final String descriptionTr = placeData!['description_tr'] ?? '';
    final String address = placeData!['address'] ?? TranslationService.tr('noAddress');
    final String category = placeData!['category'] ?? TranslationService.tr('category');
    final lang = TranslationService.currentLang;

    Future<List<String>> getTranslatedText() async {
      String nameKey = '$lang|$nameTr';
      String descKey = '$lang|$descriptionTr';

      String nameTranslated = translationCache[nameKey] ??
          (await translator.translate(nameTr, to: lang)).text;
      translationCache[nameKey] = nameTranslated;

      String descTranslated = translationCache[descKey] ??
          (await translator.translate(descriptionTr, to: lang)).text;
      translationCache[descKey] = descTranslated;

      return [nameTranslated, descTranslated];
    }

    return FutureBuilder<List<String>>(
      future: getTranslatedText(),
      builder: (context, snapshot) {
        final translatedName = snapshot.connectionState == ConnectionState.done
            ? snapshot.data![0]
            : nameTr;

        final translatedDesc = snapshot.connectionState == ConnectionState.done
            ? snapshot.data![1]
            : descriptionTr;

        return Scaffold(
          appBar: AppBar(
            title: Text(TranslationService.tr('placeDetail')),
            centerTitle: true,
          ),
          body: ListView(
            children: [
              if (imageUrls.isNotEmpty)
                SizedBox(
                  height: 250,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: imageUrls.length,
                    itemBuilder: (context, index) {
                      return Image.network(
                        imageUrls[index],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.black12,
                            alignment: Alignment.center,
                            child: const CircularProgressIndicator(),
                          );
                        },
                      );
                    },
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                  ),
                )
              else
                Image.asset(
                  'assets/images/logo.png',
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                ),

              const SizedBox(height: 10),

              if (imageUrls.length > 1)
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(imageUrls.length, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 12 : 8,
                        height: _currentPage == index ? 12 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index ? Colors.blue : Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(translatedName,
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text(translatedDesc, style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.place, color: Colors.blueAccent),
                        const SizedBox(width: 8),
                        Expanded(child: Text(address, style: const TextStyle(fontSize: 16))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.category, color: Colors.blueAccent),
                        const SizedBox(width: 8),
                        Text(category, style: const TextStyle(fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (location != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            TranslationService.tr('location'),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 200,
                            child: GoogleMap(
                              initialCameraPosition: CameraPosition(target: location!, zoom: 15),
                              markers: {
                                Marker(markerId: const MarkerId('target'), position: location!)
                              },
                              onMapCreated: (controller) => mapController = controller,
                              zoomControlsEnabled: false,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.directions, size: 24),
                            label: Text(
                              TranslationService.tr('getDirections'),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            onPressed: () => _openGoogleMaps(location!),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
