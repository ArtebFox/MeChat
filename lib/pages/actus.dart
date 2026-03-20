import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/comment_page.dart';
import 'package:mechat/pages/userprofile_page.dart';

class ActusPage extends StatelessWidget {
  const ActusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Actus",
          style: TextStyle(color: AppColors.thirdApp),
        ),
        centerTitle: true,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final posts = snapshot.data!.docs;

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final postDoc = posts[index];
              final post = (postDoc.data() as Map<String, dynamic>?) ?? {};

              final content = post['content'] ?? '';
              final username = post['username'] ?? 'Anonyme';
              final profilePic =
                  post['profilePic'] ?? "https://via.placeholder.com/150";

              final city = post['city'] ?? "Ville non précisée";
              final province = post['province'] ?? "Province non précisée";
              final langue = post['langue'];

              final likes = (post['likes'] ?? 0) as int;
              final likedBy = List<String>.from(post['likedBy'] ?? []);

              final hasLiked =
                  currentUser != null && likedBy.contains(currentUser.uid);

              final userId = (post['uid'] ?? post['userId']) as String? ?? '';

              // 🖼️ Récupère l’URL de l’image si dispo
              final imageUrl = post['imageUrl'];

              return InkWell(
                onTap: userId.isEmpty
                    ? null
                    : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserProfilePage(userId: userId),
                    ),
                  );
                },
                child: Card(
                  margin:
                  const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(profilePic),
                        ),
                        title: Text(username),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (content.isNotEmpty) ...[
                              Text(content),
                              const SizedBox(height: 8),
                            ],

                            // 🖼️ Image du post si dispo
                            if (imageUrl != null && imageUrl.toString().isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: 200,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.image_not_supported,
                                    size: 100,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),

                            if (langue != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                "#$langue",
                                style: const TextStyle(
                                  color: Colors.blueAccent,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],

                            const SizedBox(height: 8),

                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: Colors.red, width: 1),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.location_city,
                                          size: 14, color: Colors.red),
                                      const SizedBox(width: 4),
                                      Text(
                                        city,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: Colors.green, width: 1),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.map,
                                          size: 14, color: Colors.green),
                                      const SizedBox(width: 4),
                                      Text(
                                        province,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.green,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                const Icon(Icons.arrow_forward_ios, size: 14),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          TextButton.icon(
                            onPressed: () async {
                              if (currentUser == null) return;

                              if (hasLiked) {
                                await postDoc.reference.update({
                                  'likes': FieldValue.increment(-1),
                                  'likedBy':
                                  FieldValue.arrayRemove([currentUser.uid]),
                                });
                              } else {
                                await postDoc.reference.update({
                                  'likes': FieldValue.increment(1),
                                  'likedBy':
                                  FieldValue.arrayUnion([currentUser.uid]),
                                });
                              }
                            },
                            icon: Icon(
                              hasLiked
                                  ? Icons.thumb_up_alt
                                  : Icons.thumb_up_alt_outlined,
                              color: hasLiked ? Colors.blue : Colors.grey,
                            ),
                            label: Text("Like ($likes)"),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) =>
                                    DraggableScrollableSheet(
                                      expand: false,
                                      initialChildSize: 0.85,
                                      maxChildSize: 0.95,
                                      builder: (_, controller) => CommentPage(
                                        postId: postDoc.id,
                                        scrollController: controller,
                                      ),
                                    ),
                              );
                            },
                            icon: const Icon(Icons.comment_outlined),
                            label: const Text("Commenter"),
                          ),
                          TextButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.share_outlined),
                            label: const Text("Partager"),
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
      ),
    );
  }
}
