import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:istanbul_guide/screens/guide_login_screen.dart';
import '../l10n/translation_service.dart';

class GuideRegisterScreen extends StatefulWidget {
  const GuideRegisterScreen({super.key});

  @override
  State<GuideRegisterScreen> createState() => _GuideRegisterScreenState();
}

class _GuideRegisterScreenState extends State<GuideRegisterScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _picker = ImagePicker();

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final List<String> _allLanguages = [
    'Türkçe', 'İngilizce', 'Fransızca', 'Almanca', 'İspanyolca',
    'İtalyanca', 'Arapça', 'Farsça', 'Rusça', 'Çince',
    'Japonca', 'Korece', 'Yunanca', 'Portekizce', 'Hintçe',
    'Bulgarca', 'Lehçe', 'Macarca', 'Ukraynaca', 'İsveççe', 'Norveççe',
  ];
  final List<String> _selectedLanguages = [];

  final List<String> _specialties = [
    TranslationService.tr('historical'),
    TranslationService.tr('museums'),
    TranslationService.tr('natural'),
    TranslationService.tr('art'),
  ];
  final List<String> _selectedSpecialties = [];

  File? _certificateImage;
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> pickCertificateImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() => _certificateImage = File(picked.path));
    }
  }

  Future<String> uploadCertificateImage(String uid) async {
    final ref = _storage.ref().child('guide_certificates/$uid.jpg');
    final uploadTask = await ref.putFile(_certificateImage!);
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> registerGuide() async {
    if (!_formKey.currentState!.validate()) return;
    if (_certificateImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen rehber belgesi fotoğrafı yükleyin")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      final uid = userCredential.user!.uid;

      final certificateUrl = await uploadCertificateImage(uid);

      await _firestore.collection("guides").doc(uid).set({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'specialties': _selectedSpecialties,
        'languages': _selectedLanguages,
        'imageUrl': "",
        'rating': 5.0,
        'certificateImageUrl': certificateUrl,
        'isApproved': false
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(TranslationService.tr("registerSuccess"))),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: ${e.toString()}")),
      );
    }

    setState(() => _isLoading = false);
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white70),
        prefixIcon: icon != null ? Icon(icon, color: Colors.white) : null,
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white.withOpacity(0.2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (value) => value == null || value.isEmpty ? '$hint' : null,
    );
  }

  Widget _buildLanguageChips() {
    return Wrap(
      spacing: 8,
      children: _allLanguages.map((lang) {
        final isSelected = _selectedLanguages.contains(lang);
        return FilterChip(
          label: Text(lang),
          selected: isSelected,
          selectedColor: Colors.white70,
          onSelected: (selected) {
            setState(() {
              selected ? _selectedLanguages.add(lang) : _selectedLanguages.remove(lang);
            });
          },
          backgroundColor: Colors.white.withOpacity(0.2),
          labelStyle: const TextStyle(color: Colors.black),
          checkmarkColor: Colors.deepPurple,
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Center(
              child: Form(
                key: _formKey,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      TranslationService.tr("guideRegister"),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 40),
                    _buildTextField(controller: _nameController, hint: TranslationService.tr("name"), icon: Icons.person),
                    const SizedBox(height: 16),
                    _buildTextField(controller: _emailController, hint: TranslationService.tr("email"), icon: Icons.email),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _passwordController,
                      hint: TranslationService.tr("password"),
                      icon: Icons.lock,
                      obscure: _obscurePassword,
                      suffix: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(TranslationService.tr("yourSpecialties"), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _specialties.map((specialty) {
                        final isSelected = _selectedSpecialties.contains(specialty);
                        return FilterChip(
                          label: Text(specialty),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selected ? _selectedSpecialties.add(specialty) : _selectedSpecialties.remove(specialty);
                            });
                          },
                          selectedColor: Colors.white,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          labelStyle: const TextStyle(color: Colors.black),
                          checkmarkColor: Colors.deepPurple,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(TranslationService.tr("yourLanguages"), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SizedBox(height: 120, child: SingleChildScrollView(child: _buildLanguageChips())),
                    const SizedBox(height: 16),
                    Text("Rehber belgesi fotoğrafı", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: pickCertificateImage,
                      icon: const Icon(Icons.image),
                      label: Text(_certificateImage != null ? "Seçildi" : "Fotoğraf seçin"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _isLoading
                        ? const Center(child: CircularProgressIndicator(color: Colors.white))
                        : ElevatedButton(
                      onPressed: registerGuide,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        TranslationService.tr("guideRegister"),
                        style: const TextStyle(color: Colors.black, fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(TranslationService.tr("alreadyAccount"), style: const TextStyle(color: Colors.white)),
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GuideLoginScreen())),
                          child: Text(
                            TranslationService.tr("loginNow"),
                            style: const TextStyle(color: Colors.white, decoration: TextDecoration.underline, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
