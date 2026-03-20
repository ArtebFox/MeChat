import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mechat/colors/colors.dart';
import 'package:mechat/services/chat/chat_services.dart';
import 'package:mechat/services/notification/notification.dart';
import 'package:mechat/services/firebase/auth.dart';
import 'package:permission_handler/permission_handler.dart';

class ChatPage extends StatefulWidget {
  final String receiverEmail;
  final String receiverID;

  const ChatPage({
    super.key,
    required this.receiverEmail,
    required this.receiverID,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();

    final currentUser = _authService.currentUser;
    if (currentUser != null) {
      // Marquer comme lus dès l’ouverture
      _chatService.markMessagesAsRead(currentUser.uid, widget.receiverID);
    }

    _initNotifications();
  }


  /// =============================
  /// Initialisation notifications locales pour ce chat
  /// =============================
  void _initNotifications() async {
    final currentUser = _authService.currentUser;
    if (currentUser == null) return;

    final now = DateTime.now();

    // Demande la permission (Android 13+)
    final status = await Permission.notification.request();
    if (!status.isGranted) return;

    FirebaseFirestore.instance
        .collection('messages')
        .where('receiverId', isEqualTo: currentUser.uid)
        .where('timestamp', isGreaterThan: Timestamp.fromDate(now))
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data() as Map<String, dynamic>;
          if (data['senderID'] != currentUser.uid) {
            NotificationService.showNotification(
              title: data['senderName'] ?? "Nouveau message",
              body: data['message'] ?? "",
            );
          }
        }
      }
    });
  }

  /// =============================
  /// Envoi de message
  /// =============================
  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    await _chatService.sendMessage(
      widget.receiverID,
      _messageController.text.trim(),
    );
    _messageController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _scrollController.animateTo(
          _scrollController.position.minScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  /// =============================
  /// Liste des messages
  /// =============================
  Widget _buildMessageList() {
    final currentUser = _authService.currentUser;
    if (currentUser == null) {
      return const Center(child: Text("Utilisateur non connecté."));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: _chatService.getMessages(widget.receiverID, currentUser.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text("Erreur: ${snapshot.error}"));
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;
        if (docs.isNotEmpty) {
          final currentUser = _authService.currentUser;
          if (currentUser != null) {
            _chatService.markMessagesAsRead(currentUser.uid, widget.receiverID);
          }
        }

        if (docs.isEmpty) return const Center(child: Text("Commencez la conversation 👋"));

        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        return ListView(
          controller: _scrollController,
          reverse: true,
          padding: const EdgeInsets.symmetric(vertical: 10),
          children: docs.map(_buildMessageItem).toList(),
        );
      },
    );
  }

  /// =============================
  /// Item message
  /// =============================
  Widget _buildMessageItem(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    final currentUser = _authService.currentUser;
    final isSender = data["senderID"] == currentUser?.uid;

    final timestamp = data["timestamp"] != null
        ? (data["timestamp"] as Timestamp).toDate()
        : DateTime.now();

    final senderName = isSender ? "Moi" : widget.receiverEmail;

    return Align(
      alignment: isSender ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
            child: Text(
              senderName,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            decoration: BoxDecoration(
              color: isSender ? AppColors.PrimApp : Colors.grey[300],
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(12),
                topRight: const Radius.circular(12),
                bottomLeft: Radius.circular(isSender ? 12 : 0),
                bottomRight: Radius.circular(isSender ? 0 : 12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  data["message"] ?? '',
                  style: TextStyle(
                    color: isSender ? Colors.white : Colors.black,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  DateFormat('HH:mm').format(timestamp),
                  style: TextStyle(
                    fontSize: 10,
                    color: isSender ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// =============================
  /// Champ d’écriture
  /// =============================
  Widget _buildMessageInput() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: "Écris un message...",
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: AppColors.PrimApp,
              child: IconButton(
                onPressed: _sendMessage,
                icon: const Icon(Icons.send, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// =============================
  /// Build
  /// =============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        backgroundColor: AppColors.PrimApp,
        elevation: 2,
        title: Row(
          children: [
            const Icon(Icons.person, color: Colors.white),
            const SizedBox(width: 8),
            FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .doc(widget.receiverID)
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Text(
                    "...",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                  );
                }
                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Text(
                    "Utilisateur",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                  );
                }
                final data = snapshot.data!.data() as Map<String, dynamic>;
                final username = data['username'] ?? widget.receiverEmail;
                return Text(
                  username,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                );
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildMessageInput(),
        ],
      ),
    );
  }

}

