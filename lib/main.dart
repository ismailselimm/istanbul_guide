import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:istanbul_guide/screens/admin_panel_screen.dart';

import 'firebase_options.dart';
import 'l10n/translation_service.dart';
import 'screens/main_menu.dart';
import 'screens/login_screen.dart';
import 'screens/guide_panel_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print("Firebase already initialized");
  }
  await TranslationService.loadTranslations();
  runApp(RehberIstanbulApp());
}

class RehberIstanbulApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rehber İstanbul',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: StartupWrapper(), // ✅ Artık açılışta bu çalışıyor
    );
  }
}

class StartupWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: determineInitialScreen(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return snapshot.data!;
        } else {
          return LoginScreen(); // 🔒 Kullanıcı giriş yapmamış
        }
      },
    );
  }

  Future<Widget> determineInitialScreen() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return LoginScreen();

    final guideDoc = await FirebaseFirestore.instance
        .collection('guides')
        .doc(user.uid)
        .get();

    if(user.uid == 'GCczI8hMt8POt1CM6IJTfTjwUJH2'){
      return AdminPanelScreen();
  } if (guideDoc.exists) {
      return GuidePanelScreen(); // 👤 Rehber kullanıcıysa
    } else {
      return MainMenu(); // 👥 Normal kullanıcıysa
    }
  }
}
