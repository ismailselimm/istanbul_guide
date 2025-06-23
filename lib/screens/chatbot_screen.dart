import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../l10n/translation_service.dart';

class ChatbotScreen extends StatefulWidget {
  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  List<Map<String, dynamic>> messages = [];
  final TextEditingController _controller = TextEditingController();
  bool isBotTyping = false;
  List<Map<String, dynamic>> allPlaces = [];

  final List<String> knownCategories = [
    '${TranslationService.tr('historical')}',
    '${TranslationService.tr('museums')}',
    '${TranslationService.tr('natural')}',
    '${TranslationService.tr('art')}',
  ];


  @override
  void initState() {
    super.initState();
    addBotMessage(TranslationService.tr('chatbotWelcome'));
    fetchPlaces();
  }

  Future<void> fetchPlaces() async {
    final snapshot = await FirebaseFirestore.instance.collection('places').get();
    setState(() {
      allPlaces = snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    });
  }

  void addBotMessage(String text) {
    setState(() {
      messages.add({'text': text, 'isUser': false});
      isBotTyping = false;
    });
  }

  void addUserMessage(String text) {
    setState(() {
      messages.add({'text': text, 'isUser': true});
    });
  }

  void handleUserInput(String input) async {
    final text = input.trim();
    if (text.isEmpty) return;

    addUserMessage(text);
    _controller.clear();
    setState(() => isBotTyping = true);

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash-latest',
        apiKey: 'AIzaSyBWpFNp6zca3nwmazzW32SIqErueQWhn0Y',
      );

      final prompt = '''
        Sen, İstanbul'da gezilecek yerler hakkında öneriler sunan bir mobil uygulama içi asistansın.
        Kullanıcı sadece İstanbul’daki müzeler, tarihi yerler, doğa alanları veya sanat galerileri hakkında konuşabilir.
        Bunların dışındaki konulara cevap verme. Eğer konu alakasızsa kibarca uygulama konusuna yönlendir.
        Cevabın kısa, samimi, açıklayıcı ve doğrudan öneri odaklı olsun. Gereksiz detaylara girme. Kullanıcı hangi dilde 
        soru soruyorsa cevabı o dilde ver

        Kullanıcının mesajı: "$text"
        ''';

      final response = await model.generateContent([Content.text(prompt)]);

      if (response.text != null && response.text!.trim().isNotEmpty) {
        addBotMessage(response.text!.trim());
      } else {
        addBotMessage("Bot ${TranslationService.tr('aiTyping')} 😕");
      }
    } catch (e) {
      addBotMessage("Gemini ${TranslationService.tr('aiTyping')} 😕\n$e");
    }

    setState(() => isBotTyping = false);
  }

  Widget _buildChatBubble(String text, {bool isUser = false}) {
    return Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
      padding: EdgeInsets.all(12),
      margin: EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: isUser ? Colors.deepPurple[100] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [if (!isUser) BoxShadow(color: Colors.grey.shade300, blurRadius: 4)],
      ),
      child: SelectableText(text, style: TextStyle(fontSize: 16)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: Text(TranslationService.tr('chatbotTitle'), style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length + (isBotTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == messages.length && isBotTyping) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: _buildChatBubble(TranslationService.tr('aiTyping'), isUser: false),
                  );
                }

                final message = messages[index];
                return Align(
                  alignment: message['isUser'] ? Alignment.centerRight : Alignment.centerLeft,
                  child: _buildChatBubble(message['text'], isUser: message['isUser']),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              childAspectRatio: 3.2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              physics: NeverScrollableScrollPhysics(),
              children: knownCategories.map((cat) {
                return ElevatedButton.icon(
                  onPressed: () => handleUserInput(cat),
                  icon: Icon(Icons.place_outlined, size: 18, color: Colors.white),
                  label: Text(cat),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 2,
                  ),
                );
              }).toList(),
            ),
          ),
          Container(
            padding: EdgeInsets.all(12),
            margin: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: handleUserInput,
                    decoration: InputDecoration(
                      hintText: TranslationService.tr('writeMessage'),
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => handleUserInput(_controller.text),
                  child: CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    child: Icon(Icons.send, color: Colors.white),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
