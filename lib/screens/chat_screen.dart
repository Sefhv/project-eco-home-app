import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import '../services/auth_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  int? _currentUserId;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _initChat();
  }

  Future<void> _initChat() async {
    final user = await AuthService.getUser();
    setState(() { _currentUserId = user?['id']; });

    _chatService.onMessagesHistory = (messages) {
      setState(() {
        _messages.clear();
        for (var msg in messages) {
          _messages.add(Map<String, dynamic>.from(msg));
        }
        _isConnected = true;
      });
      _scrollToBottom();
    };

    _chatService.onNewMessage = (message) {
      setState(() { _messages.add(message); });
      _scrollToBottom();
    };

    _chatService.onUserConnected = (data) {
      setState(() {
        _messages.add({
          'system': true,
          'text': data['message'] ?? '${data['username']} se conectó',
        });
      });
    };

    _chatService.onUserDisconnected = (data) {
      setState(() {
        _messages.add({
          'system': true,
          'text': data['message'] ?? '${data['username']} se desconectó',
        });
      });
    };

    _chatService.onError = (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    };

    await _chatService.connect();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      _chatService.sendMessage(text);
      _messageController.clear();
    }
  }

  @override
  void dispose() {
    _chatService.disconnect();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Status bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: _isConnected ? Colors.green[50] : Colors.orange[50],
          child: Row(
            children: [
              Icon(
                _isConnected ? Icons.circle : Icons.circle_outlined,
                size: 12,
                color: _isConnected ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 8),
              Text(_isConnected ? 'Conectado al chat' : 'Conectando...'),
            ],
          ),
        ),
        // Messages list
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(12),
            itemCount: _messages.length,
            itemBuilder: (ctx, index) {
              final msg = _messages[index];

              // System message
              if (msg['system'] == true) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      msg['text'] ?? '',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ),
                );
              }

              final isMe = msg['user_id'] == _currentUserId;

              return Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  decoration: BoxDecoration(
                    color: isMe ? Colors.green[100] : Colors.grey[200],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isMe)
                        Text(
                          msg['username'] ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.green[800],
                          ),
                        ),
                      Text(msg['text'] ?? ''),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        // Input bar
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4)],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: 'Escribe un mensaje...',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _sendMessage,
                icon: const Icon(Icons.send, color: Colors.green),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
