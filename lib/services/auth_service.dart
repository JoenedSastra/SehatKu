import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool get isAvailable => Firebase.apps.isNotEmpty;
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    await credential.user?.updateDisplayName(name.trim());
    await _firestore.collection('users').doc(credential.user!.uid).set({
      'name': name.trim(), 'email': email.trim(), 'createdAt': FieldValue.serverTimestamp(),
    });
    return credential;
  }
  Future<UserCredential> login(String email, String password) => _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  Future<void> logout() => _auth.signOut();
}
