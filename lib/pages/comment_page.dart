import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';

class CommentPage extends StatefulWidget {
  final String postId;
  final ScrollController? scrollController;
  const CommentPage({super.key, required this.postId, this.scrollController});

  @override
  State<CommentPage> createState() => _CommentPageState();
}

class _CommentPageState extends State<CommentPage> {

  final TextEditingController _commentController = TextEditingController();
  final currentUser = FirebaseAuth.instance.currentUser;

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty || currentUser == null) return;

    final commentText = _commentController.text.trim();

    // Référence du post
    final postRef = FirebaseFirestore.instance.collection('posts').doc(widget.postId);

    // 1️⃣ Ajouter le commentaire
    await postRef.collection('comments').add({
      'text': commentText,
      'username': currentUser!.displayName ?? 'Anonyme',
      'profilePic': currentUser!.photoURL ?? "https://via.placeholder.com/150",
      'timestamp': FieldValue.serverTimestamp(),
      'uid': currentUser!.uid,
      'likes': 0,
      'dislikes': 0,
      'likedBy': [],
      'dislikedBy': [],
    });

    // 2️⃣ Incrémenter le compteur de commentaires
    await postRef.update({
      'commentsCount': FieldValue.increment(1),
    });

    _commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Commentaires", ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔥 Liste des commentaires
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('posts')
                  .doc(widget.postId)
                  .collection('comments')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text("Aucun commentaire pour l’instant 😅"),
                  );
                }

                final comments = snapshot.data!.docs;

                return ListView.separated(
                  controller: widget.scrollController,
                  padding: const EdgeInsets.all(10),
                  itemCount: comments.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final comment = comments[index].data() as Map<String, dynamic>;

                    final text = comment['text'] ?? '';
                    final username = comment['username'] ?? 'Anonyme';
                    final profilePic = comment['profilePic'] ?? "https://via.placeholder.com/150";
                    final timestamp = comment['timestamp'] as Timestamp?;
                    final date = timestamp?.toDate();

                    final likes = comment['likes'] ?? 0;
                    final dislikes = comment['dislikes'] ?? 0;
                    final likedBy = List<String>.from(comment['likedBy'] ?? []);
                    final dislikedBy = List<String>.from(comment['dislikedBy'] ?? []);

                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.thirdApp,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Avatar
                          CircleAvatar(
                            backgroundImage: NetworkImage(profilePic),
                            radius: 20,
                          ),
                          const SizedBox(width: 10),

                          // Nom + commentaire + date + like/dislike
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "$username  ",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: text,
                                        style: const TextStyle(
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (date != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}",
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 8),

                                // 👍👎 Like/Dislike Row
                                Row(
                                  children: [
                                    // 👍 Bouton Like
                                    IconButton(
                                      icon: Icon(
                                        Icons.thumb_up,
                                        color: likedBy.contains(currentUser!.uid)
                                            ? AppColors.PrimApp
                                            : Colors.grey,
                                      ),
                                      onPressed: () async {
                                        final commentRef = comments[index].reference;

                                        if (likedBy.contains(currentUser!.uid)) {
                                          // Déjà liké → enlever
                                          await commentRef.update({
                                            'likes': FieldValue.increment(-1),
                                            'likedBy': FieldValue.arrayRemove([currentUser!.uid]),
                                          });
                                        } else {
                                          // Ajouter le like
                                          await commentRef.update({
                                            'likes': FieldValue.increment(1),
                                            'likedBy': FieldValue.arrayUnion([currentUser!.uid]),
                                          });

                                          // Enlever le dislike si existant
                                          if (dislikedBy.contains(currentUser!.uid)) {
                                            await commentRef.update({
                                              'dislikes': FieldValue.increment(-1),
                                              'dislikedBy': FieldValue.arrayRemove([currentUser!.uid]),
                                            });
                                          }
                                        }
                                      },
                                    ),
                                    Text("$likes"),

                                    const SizedBox(width: 16),

                                    // 👎 Bouton Dislike
                                    IconButton(
                                      icon: Icon(
                                        Icons.thumb_down,
                                        color: dislikedBy.contains(currentUser!.uid)
                                            ? Colors.red
                                            : Colors.grey,
                                      ),
                                      onPressed: () async {
                                        final commentRef = comments[index].reference;

                                        if (dislikedBy.contains(currentUser!.uid)) {
                                          // Déjà disliké → enlever
                                          await commentRef.update({
                                            'dislikes': FieldValue.increment(-1),
                                            'dislikedBy': FieldValue.arrayRemove([currentUser!.uid]),
                                          });
                                        } else {
                                          // Ajouter le dislike
                                          await commentRef.update({
                                            'dislikes': FieldValue.increment(1),
                                            'dislikedBy': FieldValue.arrayUnion([currentUser!.uid]),
                                          });

                                          // Enlever le like si existant
                                          if (likedBy.contains(currentUser!.uid)) {
                                            await commentRef.update({
                                              'likes': FieldValue.increment(-1),
                                              'likedBy': FieldValue.arrayRemove([currentUser!.uid]),
                                            });
                                          }
                                        }
                                      },
                                    ),
                                    Text("$dislikes"),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // 📝 Champ de saisie moderne
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Champ texte arrondi
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: "Écrire un commentaire...",
                        filled: true,
                        fillColor: Colors.grey[200],
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Bouton envoyer rond
                  GestureDetector(
                    onTap: _addComment,
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.PrimApp,
                      child: const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

  }
}




