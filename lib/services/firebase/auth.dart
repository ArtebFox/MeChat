import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🔹 Utilisateur courant
  User? get currentUser => _auth.currentUser;

  /// 🔹 Stream (login/logout en temps réel)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ----------------------------------------------------
  // LOGIN / REGISTER
  // ----------------------------------------------------

  /// 🔹 Login email & mot de passe
  Future<User?> loginWithEmailAndPassword(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await setUserOnlineStatus(true);
      return cred.user;
    } catch (e) {
      print("Erreur login: $e");
      return null;
    }
  }

  /// 🔹 Création utilisateur email & mot de passe
  Future<User?> createUserWithEmailAndPassword(
      String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = cred.user;
      if (user != null) {
        await _firestore.collection("users").doc(user.uid).set({
          'uid': user.uid,
          'email': email,
          'username': '', // à compléter plus tard
          'photoUrl': '',
          'bio': '',
          'createdAt': FieldValue.serverTimestamp(),
          'isOnline': true,
        });
      }
      return user;
    } catch (e) {
      print("Erreur register: $e");
      return null;
    }
  }

  /// 🔹 Login via Google
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser =
      await GoogleSignIn.standard().signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final cred = await _auth.signInWithCredential(credential);
      final user = cred.user;

      if (user != null) {
        final userDoc = await _firestore.collection("users").doc(user.uid).get();

        if (!userDoc.exists) {
          await _firestore.collection("users").doc(user.uid).set({
            'uid': user.uid,
            'email': user.email,
            'username': user.displayName ?? '',
            'photoUrl': user.photoURL ?? '',
            'bio': '',
            'createdAt': FieldValue.serverTimestamp(),
            'isOnline': true,
          });
        } else {
          await setUserOnlineStatus(true);
        }
      }
      return user;
    } catch (e) {
      print("Erreur Google login: $e");
      return null;
    }
  }

  // ----------------------------------------------------
  // LOGOUT / STATUS
  // ----------------------------------------------------

  /// 🔹 Logout propre
  Future<void> logout() async {
    try {
      await setUserOnlineStatus(false); // marquer hors-ligne
      await _auth.signOut();
      await GoogleSignIn.standard().signOut(); // si user Google
    } catch (e) {
      print("Erreur logout: $e");
    }
  }

  /// 🔹 Mettre à jour le statut "en ligne"
  Future<void> setUserOnlineStatus(bool isOnline) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection("users").doc(user.uid).update({
        "isOnline": isOnline,
        "lastSeen": FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> saveDeviceToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'fcmToken': token,
      });
    }
  }
}
