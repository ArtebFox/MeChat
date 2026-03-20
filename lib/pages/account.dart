import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/editprofil_page.dart';
import 'package:mechat/pages/redirection_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;



    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text("Aucun utilisateur connecté", style: TextStyle(fontSize: 18)),
        ),
      );
    }

    final userRef = FirebaseFirestore.instance.collection("users").doc(user.uid);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.PrimApp,
        title: const Text("Mon Profil", style: TextStyle(color: AppColors.thirdApp)),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: userRef.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>? ?? {};
          final username = userData['username'] ?? user.displayName ?? "Utilisateur";
          final bio = userData['bio'] ?? '';
          final photoUrl = userData['photoUrl'] ?? user.photoURL ?? "https://via.placeholder.com/150";

          final followers = List<String>.from(userData['followers'] ?? []);
          final following = List<String>.from(userData['following'] ?? []);
          final followersCount = (userData['followersCount'] ?? followers.length) as int;
          final followingCount = (userData['followingCount'] ?? following.length) as int;

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                CircleAvatar(radius: 50, backgroundImage: NetworkImage(photoUrl)),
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

                // Followers / Following
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      children: [
                        Text('$followersCount', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const Text('Followers'),
                      ],
                    ),
                    const SizedBox(width: 24),
                    Column(
                      children: [
                        Text('$followingCount', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const Text('Following'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Boutons modifier / logout
                ListTile(
                  leading: const Icon(Icons.edit),
                  title: const Text("Modifier le profil"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => EditProfilePage()),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text("Paramètres"),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text("Se déconnecter"),
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const RedirectionPage()),
                          (route) => false,
                    );
                  },
                ),

                const Divider(height: 30),

                // Publications
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Mes publications", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 8),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('posts')
                      .where('userId', isEqualTo: user.uid)
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
                  builder: (context, postsSnap) {
                    if (postsSnap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!postsSnap.hasData || postsSnap.data!.docs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Tu n'as encore rien publié."),
                      );
                    }

                    final docs = postsSnap.data!.docs;
                    return ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: docs.length,
                      itemBuilder: (context, i) {
                        final post = docs[i].data() as Map<String, dynamic>;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: NetworkImage(post['profilePic'] ?? photoUrl),
                          ),
                          title: Text(post['username'] ?? username),
                          subtitle: Text(post['content'] ?? ''),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
