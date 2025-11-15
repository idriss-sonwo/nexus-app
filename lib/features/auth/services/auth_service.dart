import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:nexus/features/auth/data/auth_user_model.dart';


class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // 🔥 Récupérer le token FCM de l’appareil
  Future<String?> _getFcmToken() async {
    try {
      return await _messaging.getToken();
    } catch (e) {
      print("Erreur FCM: $e");
      return null;
    }
  }

  Future<AuthUserModel?> registerWithEmail(String email, String password, String name) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = credential.user;
    final fcmToken = await _getFcmToken();

    if (user != null) {
      final newUser = AuthUserModel(
        uid: user.uid,
        name: name,
        email: email,
        fcmToken: fcmToken,
      );
      await _db.collection('users').doc(user.uid).set(newUser.toMap());
      return newUser;
    }
    return null;
  }

  Future<AuthUserModel?> loginWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
    final user = credential.user;
    final fcmToken = await _getFcmToken();

    if (user != null) {
      final docRef = _db.collection('users').doc(user.uid);
      final doc = await docRef.get();

      if (doc.exists) {
        await docRef.update({'fcmToken': fcmToken}); // mise à jour du token
        return AuthUserModel.fromMap(doc.data()!);
      }
    }
    return null;
  }

  Future<void> logout() async => _auth.signOut();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
