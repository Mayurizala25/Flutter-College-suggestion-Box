import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _google = GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<AppUser> login({required String email, required String password}) =>
      signInWithEmail(email: email, password: password);

  Future<AppUser> signup({
    required String name,
    required String email,
    required String password,
  }) => signUp(name: name, email: email, password: password);

  Future<void> forgotPassword(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> logout() => signOut();

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name);

    final userDoc = AppUser(
      uid: user.uid,
      name: name,
      email: email,
      role: 'student',
      createdAt: Timestamp.now(),
    );

    await _firestore.collection('users').doc(user.uid).set(userDoc.toMap());
    return userDoc;
  }

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = cred.user!;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return AppUser.fromMap(doc.data()!);
    }
    // fallback if user doc missing
    final u = AppUser(
      uid: user.uid,
      name: user.displayName ?? 'User',
      email: user.email ?? email,
      role: 'student',
      createdAt: Timestamp.now(),
    );
    await _firestore.collection('users').doc(user.uid).set(u.toMap());
    return u;
  }

  Future<AppUser> signInWithGoogle() async {
    final googleUser = await _google.signIn();
    if (googleUser == null) throw FirebaseAuthException(code: 'cancelled');
    final googleAuth = await googleUser.authentication;

    final cred = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final userCred = await _auth.signInWithCredential(cred);
    final user = userCred.user!;

    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();
    if (doc.exists) {
      return AppUser.fromMap(doc.data()!);
    }

    final newUser = AppUser(
      uid: user.uid,
      name: user.displayName ?? 'User',
      email: user.email ?? '',
      role: 'student',
      createdAt: Timestamp.now(),
    );
    await docRef.set(newUser.toMap());
    return newUser;
  }

  Future<void> signOut() async {
    await _google.signOut();
    await _auth.signOut();
  }
}
