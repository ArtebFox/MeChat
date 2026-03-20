import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// ID de chat déterministe basé sur les 2 uids (ordre trié)
  String _chatIdFor(String a, String b) {
    final pair = [a, b]..sort();
    return '${pair[0]}_${pair[1]}';
  }

  /// S’assure que le doc chat existe, sinon le crée
  Future<String> _ensureChat(String me, String other) async {
    final chatId = _chatIdFor(me, other);
    final ref = _firestore.collection('chats').doc(chatId);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'participants': [me, other],
        'lastMessage': '',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    return chatId;
  }

  /// Stream des utilisateurs (utile pour DiscussionPage)
  Stream<List<Map<String, dynamic>>> getUserStream() {
    return _firestore.collection('users').snapshots().map((qs) {
      return qs.docs.map((d) {
        final data = d.data();
        data['uid'] = d.id;
        return data;
      }).toList();
    });
  }

  /// Envoi d’un message
  Future<void> sendMessage(String receiverId, String text) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Utilisateur non connecté.');

    final chatId = await _ensureChat(user.uid, receiverId);
    final msg = {
      'senderID': user.uid,
      'receiverID': receiverId,
      'message': text,
      'timestamp': FieldValue.serverTimestamp(),
      'seenBy': [user.uid], // l’expéditeur l’a déjà vu
    };

    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add(msg);

    await _firestore.collection('chats').doc(chatId).set({
      'lastMessage': text,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Stream des messages
  Stream<QuerySnapshot> getMessages(String receiverId, String currentUserId) {
    final chatId = _chatIdFor(receiverId, currentUserId);
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// Stream du dernier message (DiscussionPage)
  Stream<QuerySnapshot> getLastMessageStream(
      String currentUserId, String otherUserId) {
    final chatId = _chatIdFor(currentUserId, otherUserId);
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots();
  }

  /// Nombre de messages non lus (DiscussionPage)
  Stream<int> getUnreadMessagesCount(
      String currentUserId, String otherUserId) {
    final chatId = _chatIdFor(currentUserId, otherUserId);
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('receiverID', isEqualTo: currentUserId) // je suis le destinataire
        .where('seenBy', arrayContains: otherUserId) // vu par l’expéditeur, pas encore par moi
        .snapshots()
        .map((snapshot) {
      // On ne compte que ceux que je n’ai PAS encore vus
      return snapshot.docs
          .where((doc) {
        final seenBy = List<String>.from(doc['seenBy'] ?? []);
        return !seenBy.contains(currentUserId);
      })
          .length;
    });
  }

  /// Marquer tous les messages de otherUser comme lus
  Future<void> markMessagesAsRead(String currentUserId, String otherUserId) async {
    final chatId = _chatIdFor(currentUserId, otherUserId);
    final query = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('receiverID', isEqualTo: currentUserId)
        .get();

    for (var doc in query.docs) {
      final seenBy = List<String>.from(doc['seenBy'] ?? []);
      if (!seenBy.contains(currentUserId)) {
        await doc.reference.update({
          'seenBy': FieldValue.arrayUnion([currentUserId])
        });
      }
    }
  }
  Stream<List<Map<String, dynamic>>> getActiveChats(String currentUserId) {
    return FirebaseFirestore.instance
        .collection('chats')
        .where('participants', arrayContains: currentUserId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      List<Map<String, dynamic>> users = [];
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final otherId = (data['participants'] as List).firstWhere(
              (id) => id != currentUserId,
          orElse: () => null,
        );
        if (otherId == null) continue; // ignore ce doc

        final userSnap = await FirebaseFirestore.instance.collection('users').doc(otherId).get();
        if (userSnap.exists) {
          final userData = userSnap.data()!;
          userData['uid'] = userSnap.id;
          users.add(userData);
        }
      }
      return users;
    });
  }

}
