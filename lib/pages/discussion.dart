import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // pour formater l'heure
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/chat_page.dart';
import 'package:mechat/services/chat/chat_services.dart';
import 'package:mechat/services/firebase/auth.dart';

class DiscussionPage extends StatefulWidget {
  const DiscussionPage({super.key});

  @override
  State<DiscussionPage> createState() => _DiscussionPageState();
}

class _DiscussionPageState extends State<DiscussionPage> {
  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();

  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchText = '';

  void _startSearch() {
    setState(() => _isSearching = true);
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchText = '';
      _searchController.clear();
    });
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text.trim().toLowerCase();
      });
    });

    _authService.setUserOnlineStatus(true); // En ligne
  }

  @override
  void dispose() {
    _authService.setUserOnlineStatus(false); // Hors ligne
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: _isSearching
            ? TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(color: AppColors.thirdApp),
          decoration: const InputDecoration(
            hintText: 'Rechercher...',
            hintStyle: TextStyle(color: Colors.white54),
            border: InputBorder.none,
          ),
        )
            : const Text(
          "Discussions",
          style: TextStyle(color: AppColors.thirdApp),
        ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search,
                color: AppColors.thirdApp),
            onPressed: _isSearching ? _stopSearch : _startSearch,
          ),
        ],
        backgroundColor: AppColors.PrimApp,
        elevation: 2,
      ),
      body: _buildUserList(),
    );
  }
  Widget _buildUserList() {
    final currentUser = _authService.currentUser;
    if (currentUser == null) {
      return const Center(child: Text("Aucun utilisateur connecté."));
    }

    // 🔥 On va chercher les "chats" où l'utilisateur courant est dedans
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("chats").snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text("Erreur lors du chargement."));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final chatDocs = snapshot.data!.docs;

        final exchangedUserIds = <String>{};

        for (var doc in chatDocs) {
          final chatId = doc.id;
          // un chatId ressemble à "uid1_uid2"
          final participants = chatId.split("_");

          if (participants.contains(currentUser.uid)) {
            participants.remove(currentUser.uid);
            if (participants.isNotEmpty) {
              exchangedUserIds.add(participants.first);
            }
          }
        }

        if (exchangedUserIds.isEmpty) {
          return const Center(child: Text("Aucune conversation existante, Go Dm tes potes 🤩."));
        }

        // 🔥 On va chercher uniquement les users avec qui tu as déjà discuté
        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: _chatService.getUserStream(),
          builder: (context, userSnapshot) {
            if (!userSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final users = userSnapshot.data!
                .where((user) =>
            exchangedUserIds.contains(user["uid"]) &&
                user["email"] != currentUser.email &&
                user["email"]
                    .toString()
                    .toLowerCase()
                    .contains(_searchText))
                .toList();

            if (users.isEmpty) {
              return const Center(child: Text("Aucune discussion trouvée."));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: users.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final user = users[index];
                return _buildUserListItem(user);
              },
            );
          },
        );
      },
    );
  }


  Widget _buildUserListItem(Map<String, dynamic> userData) {
    final bool isOnline = userData['isOnline'] == true;
    final currentUser = FirebaseAuth.instance.currentUser;

    return StreamBuilder<QuerySnapshot>(
      stream: _chatService.getLastMessageStream(
          currentUser!.uid, userData["uid"]),
      builder: (context, snapshot) {
        String lastMessage = "Démarrer une conversation 💬";
        String time = "";

        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          final doc = snapshot.data!.docs.first;
          lastMessage = doc["message"] ?? "";
          final timestamp = doc["timestamp"] as Timestamp?;
          if (timestamp != null) {
            final date = timestamp.toDate();
            time = DateFormat.Hm().format(date); // ex: 14:32
          }
        }

        return StreamBuilder<int>(
          stream: _chatService.getUnreadMessagesCount(
              currentUser.uid, userData["uid"]),
          builder: (context, countSnapshot) {
            final unreadCount = countSnapshot.data ?? 0;

            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatPage(
                      receiverEmail: userData["email"],
                      receiverID: userData["uid"],
                    ),
                  ),
                );
              },
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Avatar + statut en ligne
                    Stack(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.PrimApp,
                          child: Icon(Icons.person, color: AppColors.thirdApp),
                        ),
                        if (isOnline)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),

                    // Nom + dernier message
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userData["username"] ?? userData["email"] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 4),
                          Text(
                            lastMessage,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Heure + badge non lus
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          time,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (unreadCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              unreadCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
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
