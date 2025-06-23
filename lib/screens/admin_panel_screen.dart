import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final CollectionReference guidesRef = FirebaseFirestore.instance.collection('guides');

  @override
  void initState() {
    _tabController = TabController(length: 3, vsync: this);
    super.initState();
  }

  Future<void> updateApproval(String docId, bool? isApproved) async {
    await guidesRef.doc(docId).update({'isApproved': isApproved});
  }

  Future<void> deleteGuide(String docId) async {
    await guidesRef.doc(docId).update({'isApproved': null});
  }
  Future<void> logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Çıkış Yap"),
        content: const Text("Çıkış yapmak istediğinize emin misiniz?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("İptal"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Evet"),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen()),
              (route) => false,
        );
      }
    }
  }


  Widget buildGuideCard(Map<String, dynamic> data, String docId, {required String status}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(data['name'] ?? 'İsimsiz', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text("Email: ${data['email']}"),
            Text("Diller: ${(data['languages'] as List?)?.join(', ') ?? '-'}"),
            Text("Uzmanlıklar: ${(data['specialties'] as List?)?.join(', ') ?? '-'}"),
            if (status == 'pending' && (data['certificateImageUrl'] ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    child: Image.network(data['certificateImageUrl'], fit: BoxFit.contain),
                  ),
                ),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    image: DecorationImage(
                      image: NetworkImage(data['certificateImageUrl']),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (status == 'pending')
                  ElevatedButton.icon(
                    onPressed: () => updateApproval(docId, true),
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: const Text("Onayla"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
                if (status != 'deleted') ...[
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Hesabı Kapat"),
                        content: const Text("Bu rehberin hesabını kapatmak istiyor musunuz?"),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
                          TextButton(
                            onPressed: () async {
                              await deleteGuide(docId);
                              Navigator.pop(context);
                            },
                            child: const Text("Evet", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    ),
                    icon: const Icon(Icons.delete),
                    label: const Text("Hesabı Kapat"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTabContent({required String status}) {
    late Query query;

    if (status == 'approved') {
      query = guidesRef.where('isApproved', isEqualTo: true);
    } else if (status == 'pending') {
      query = guidesRef.where('isApproved', isEqualTo: false);
    } else {
      query = guidesRef.where('isApproved', isNull: true);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return Center(
            child: Text(
              status == 'approved'
                  ? "Kayıtlı rehber bulunamadı."
                  : status == 'pending'
                  ? "Onay bekleyen rehber yok."
                  : "Hesabı kapatılan rehber yok.",
            ),
          );
        }

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final docId = docs[index].id;
            return buildGuideCard(data, docId, status: status);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Admin Panel - Rehberler",
          style: TextStyle(color: Colors.black),
          ),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Çıkış Yap',
              onPressed: logout,
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 15, color: Colors.black54),
            tabs: const [
              Tab(text: "Kayıtlı Rehberler"),
              Tab(text: "Onay Bekleyenler"),
              Tab(text: "Kapatılan Hesaplar"),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            buildTabContent(status: 'approved'),
            buildTabContent(status: 'pending'),
            buildTabContent(status: 'deleted'),
          ],
        ),
      ),
    );
  }
}
