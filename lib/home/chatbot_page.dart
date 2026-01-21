import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../auth/chatbot_service.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final ChatbotService _chatbotService = ChatbotService();
  final _storage = const FlutterSecureStorage();
  final _messageController = TextEditingController();

  final List<Map<String, String>> _messages = [];

  bool _isLoading = false;
  final Color primaryColor = const Color(0xFF6A5AE0);

  @override
  void initState() {
    super.initState();
    _addGreeting();
  }

  // 🔥 Sambutan awal
  void _addGreeting() {
    _messages.add({
      'role': 'bot',
      'text':
          "Halo sobat! \n\n"
          "Saya AI Furniture Assistant \n"
          "Siap bantu kamu jawab pertanyaan kerkait perawatan, pemilihan "
          "dan desain furniture \n\n"
          "Silakan tanya apa saja yaa~"
    });
  }

  // ================= SEND MESSAGE =================
  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final userMsg = _messageController.text;

    setState(() {
      _messages.add({
        'role': 'user',
        'text': userMsg,
      });
      _isLoading = true;
      _messageController.clear();
    });

    try {
      final token = await _storage.read(key: 'jwt_token');

      // ⏳ TIMEOUT 5 MENIT
      final reply = await _chatbotService
          .sendMessage(token!, userMsg)
          .timeout(const Duration(minutes: 5));

      setState(() {
        _messages.add({
          'role': 'bot',
          'text': reply,
        });
      });
    } on TimeoutException {
      setState(() {
        _messages.add({
          'role': 'bot',
          'text': "⏳ Server terlalu lama merespon (timeout 5 menit)",
        });
      });
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'bot',
          'text': "❌ Gagal menghubungi chatbot",
        });
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("AI Furniture Assistant"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';

                return _buildBubble(msg['text']!, isUser);
              },
            ),
          ),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: CircularProgressIndicator(),
            ),

          _buildInput(),
        ],
      ),
    );
  }

  // ================= BUBBLE =================
  Widget _buildBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) _buildBotAvatar(),

          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(14),
            constraints: const BoxConstraints(maxWidth: 280),
            decoration: BoxDecoration(
              color: isUser ? primaryColor : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                )
              ],
            ),
            child: Text(
              text,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black87,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotAvatar() {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: const CircleAvatar(
        backgroundColor: Color(0xFF6A5AE0),
        child: Icon(Icons.smart_toy, color: Colors.white),
      ),
    );
  }

  // ================= INPUT =================
  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                hintText: "Tanya soal furniture...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            icon: const Icon(Icons.send),
            color: primaryColor,
            onPressed: _isLoading ? null : _sendMessage,
          ),
        ],
      ),
    );
  }
}
