
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/actus.dart';
import 'package:mechat/pages/chat_page.dart';
import 'package:mechat/pages/comment_page.dart';


class UserProfilePage extends StatefulWidget {
  final String userId;
  const UserProfilePage({super.key, required this.userId});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final currentUser = FirebaseAuth.instance.currentUser;

  bool _loadingAction = false;

  Future<void> _toggleFollow(String targetUid, bool currentlyFollowing) async {
    if (currentUser == null) return; // should show login

    setState(() => _loadingAction = true);
    final meRef = FirebaseFirestore.instance.collection('users').doc(currentUser!.uid);
    final targetRef = FirebaseFirestore.instance.collection('users').doc(targetUid);

    try {
      if (currentlyFollowing) {
        // unfollow
        await targetRef.update({
          'followers': FieldValue.arrayRemove([currentUser!.uid]),
          'followersCount': FieldValue.increment(-1),
        });

        // ensure my doc contains following array (set merge in case missing)
        await meRef.set({
          'following': FieldValue.arrayRemove([targetUid]),
          'followingCount': FieldValue.increment(-1),
        }, SetOptions(merge: true));
      } else {
        // follow
        await targetRef.set({
          'followers': FieldValue.arrayUnion([currentUser!.uid]),
          'followersCount': FieldValue.increment(1),
        }, SetOptions(merge: true));

        await meRef.set({
          'following': FieldValue.arrayUnion([targetUid]),
          'followingCount': FieldValue.increment(1),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      // En production, loguer l'erreur et notifier l'utilisateur
      debugPrint('Follow/unfollow error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Action impossible, réessaye plus tard')),
      );
    } finally {
      if (mounted) setState(() => _loadingAction = false);
    }
  }

  Future<void> _openChatWithUser(BuildContext context, String otherUid, String otherName, String otherPic) async {
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connecte-toi pour envoyer un message')),
      );
      return;
    }

    // chatId déterministe pour éviter doublons
    final ids = [currentUser!.uid, otherUid]..sort();
    final chatId = ids.join('_');
    final chatRef = FirebaseFirestore.instance.collection('chats').doc(chatId);

    final chatSnapshot = await chatRef.get();
    if (!chatSnapshot.exists) {
      await chatRef.set({
        'participants': [currentUser!.uid, otherUid],
        'participantsData': {
          currentUser!.uid: {
            'username': currentUser!.displayName ?? '',
            'photoUrl': currentUser!.photoURL ?? '',
          },
          otherUid: {
            'username': otherName,
            'photoUrl': otherPic,
          }
        },
        'lastMessage': '',
        'timestamp': FieldValue.serverTimestamp(),
      });
    }

    // Navigate to ChatPage (stub below). Si tu as déjà une page chat, remplace la navigation.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatPage(
          receiverEmail: otherName ,
          receiverID: otherUid ,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userRef = FirebaseFirestore.instance.collection('users').doc(widget.userId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: userRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Utilisateur introuvable'));
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;

          final username = userData['username'] ?? 'Utilisateur';
          final bio = userData['bio'] ?? '';
          final photoUrl = userData['photoUrl'] ?? 'https://via.placeholder.com/150';
          final followers = List<String>.from(userData['followers'] ?? []);
          final following = List<String>.from(userData['following'] ?? []);

          final followersCount = (userData['followersCount'] ?? followers.length) as int;
          final followingCount = (userData['followingCount'] ?? following.length) as int;

          final amIFollowing = currentUser != null && followers.contains(currentUser!.uid);

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 50,
                  backgroundImage: NetworkImage(photoUrl),
                ),
                const SizedBox(height: 12),
                Text(username, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                if (bio.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(bio, textAlign: TextAlign.center),
                  ),
                ],

                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      children: [Text('$followersCount', style: const TextStyle(fontWeight: FontWeight.bold)), const Text('Followers')],
                    ),
                    const SizedBox(width: 24),
                    Column(
                      children: [Text('$followingCount', style: const TextStyle(fontWeight: FontWeight.bold)), const Text('Following')],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Actions: Follow / DM
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _loadingAction
                          ? null
                          : () async {
                        if (currentUser == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Connecte-toi pour suivre')),
                          );
                          return;
                        }

                        await _toggleFollow(widget.userId, amIFollowing);
                      },
                      child: _loadingAction
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text( amIFollowing ? 'Se désaboné' : 'Suivre', style: const TextStyle(color: AppColors.SecApp)),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => _openChatWithUser(context, widget.userId, username, photoUrl),
                      child: const Icon(Icons.message, color: AppColors.PrimApp),
                    ),
                  ],
                ),

                const Divider(height: 30),

                // Liste des posts de l'utilisateur
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Publications de $username", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('posts')
                      .where('userId', isEqualTo: widget.userId)
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
                  builder: (context, postsSnap) {
                    if (postsSnap.connectionState == ConnectionState.waiting) {
                      // Montre juste un loader initial le temps de la première réponse
                      return const SizedBox(
                        height: 80,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (postsSnap.hasError) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Erreur de chargement des publications'),
                      );
                    }

                    if (!postsSnap.hasData || postsSnap.data!.docs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Aucune publication'),
                      );
                    }

                    final docs = postsSnap.data!.docs;

                    return ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: docs.length,
                      itemBuilder: (context, i) {
                        final p = docs[i].data() as Map<String, dynamic>;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: NetworkImage(p['profilePic'] ?? 'https://via.placeholder.com/150'),
                          ),
                          title: Text(p['username'] ?? ''),
                          subtitle: Text(p['content'] ?? ''),
                        );
                      },
                    );
                  },
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
