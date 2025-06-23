import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:istanbul_guide/screens/login_screen.dart';
import '../l10n/translation_service.dart';
import 'chat_screen.dart';

class GuidePanelScreen extends StatefulWidget {
  const GuidePanelScreen({super.key});

  @override
  State<GuidePanelScreen> createState() => _GuidePanelScreenState();
}

class _GuidePanelScreenState extends State<GuidePanelScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? _guideData;
  List<Map<String, dynamic>> _messagedUsers = [];
  bool _isLoading = true;
  bool _loadingMessages = true;

  @override
  void initState() {
    super.initState();
    fetchGuideData();
    fetchMessagedUsers();
  }

  Future<void> fetchGuideData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final doc = await _firestore.collection("guides").doc(uid).get();
    if (doc.exists) {
      setState(() {
        _guideData = doc.data();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> fetchMessagedUsers() async {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return;

    final convSnapshots = await _firestore.collection('conversations').get();
    final Set<String> userIds = {};

    for (var conv in convSnapshots.docs) {
      final convId = conv.id;
      if (convId.contains(currentUserId)) {
        final parts = convId.split('_');
        final otherUserId = parts.first == currentUserId ? parts.last : parts.first;
        userIds.add(otherUserId);
      }
    }

    final fetchedUsers = <Map<String, dynamic>>[];

    for (var uid in userIds) {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        fetchedUsers.add({
          'uid': uid,
          'name': userDoc['name'],
          'email': userDoc['email'],
        });
      }
    }

    setState(() {
      _messagedUsers = fetchedUsers;
      _loadingMessages = false;
    });
  }

  Future<void> _pickProfileImage() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(TranslationService.tr("email")), // Örnek çeviri, gerekirse değiştir
              onTap: () async {
                Navigator.pop(context);
                final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                if (picked != null) {
                  final file = File(picked.path);
                  final uid = FirebaseAuth.instance.currentUser!.uid;
                  final ref = FirebaseStorage.instance.ref().child('profile_images/$uid.jpg');
                  await ref.putFile(file);
                  final url = await ref.getDownloadURL();
                  await FirebaseFirestore.instance.collection("guides").doc(uid).update({
                    'imageUrl': url,
                  });
                  fetchGuideData();
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: Text("Fotoğrafı Kaldır"),
              onTap: () async {
                Navigator.pop(context);
                final uid = FirebaseAuth.instance.currentUser!.uid;
                await FirebaseFirestore.instance.collection("guides").doc(uid).update({
                  'imageUrl': '',
                });
                fetchGuideData();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(TranslationService.tr("logout")),
        content: Text(TranslationService.tr("logoutConfirm")),
        actions: [
          TextButton(
            child: Text(TranslationService.tr("cancel")),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: Text(TranslationService.tr("logout")),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await _auth.signOut();
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) =>  LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Rehber Paneli"),
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF4F6FD),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _guideData == null
          ? Center(child: Text("Rehber bilgisi bulunamadı."))
          : Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey[300],
                      backgroundImage: (_guideData!['imageUrl'] != null &&
                          _guideData!['imageUrl'].toString().isNotEmpty)
                          ? NetworkImage(_guideData!['imageUrl'])
                          : null,
                      child: (_guideData!['imageUrl'] == null ||
                          _guideData!['imageUrl'].toString().isEmpty)
                          ? const Icon(Icons.person, size: 40, color: Colors.white)
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: _pickProfileImage,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                          ),
                          child: const Icon(Icons.edit, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      if(_guideData!['isApproved'] == null)...[
                        Text('Hesabınız kapatıldı!',style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 17
                        ),)
                  ]else if(_guideData!['isApproved'] == false)...[
                        Text('Onay bekleniyor...',style: TextStyle(
                            color: Colors.green,
                            fontSize: 17
                        ),)
                      ]else...[
                        Text('Onaylanmış hesap ✅',style: TextStyle(
                            color: Colors.green,
                            fontSize: 17
                        ),)
                      ],
                      Text(_guideData!['name'] ?? '',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(_guideData!['email'] ?? '',
                          style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                ),
                IconButton(onPressed: _logout, icon: const Icon(Icons.logout))
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(TranslationService.tr("yourSpecialties"),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: List<Widget>.from(
                    (_guideData!['specialties'] as List<dynamic>).map(
                          (spec) => Chip(label: Text(spec)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(TranslationService.tr("yourLanguages"),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: List<Widget>.from(
                    (_guideData!['languages'] as List<dynamic>).map(
                          (lang) => Chip(label: Text(lang)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text("📩 ${TranslationService.tr("chat")}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loadingMessages
                ? const Center(child: CircularProgressIndicator())
                : _messagedUsers.isEmpty
                ? Center(child: Text(TranslationService.tr("noMessagesYet")))
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _messagedUsers.length,
              itemBuilder: (context, index) {
                final user = _messagedUsers[index];
                final myUid = _auth.currentUser!.uid;
                final conversationId = [user['uid'], myUid]..sort();
                final convId = conversationId.join('_');

                return FutureBuilder<QuerySnapshot>(
                  future: _firestore
                      .collection('conversations')
                      .doc(convId)
                      .collection('messages')
                      .orderBy('timestamp', descending: true)
                      .limit(1)
                      .get(),
                  builder: (context, snapshot) {
                    String lastMessage = TranslationService.tr("noMessagesYet");
                    String lastSenderId = "";

                    if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                      final data = snapshot.data!.docs.first.data() as Map<String, dynamic>;
                      lastMessage = data['message'] ?? '';
                      lastSenderId = data['senderId'] ?? '';
                    }

                    final bool isMine = lastSenderId == myUid;

                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 3,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(user['name']),
                        subtitle: Text(
                          isMine ? "Sen: $lastMessage" : lastMessage,
                          style: TextStyle(
                            fontWeight: isMine ? FontWeight.normal : FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chat_bubble_outline),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                receiverId: user['uid'],
                                receiverName: user['name'],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
