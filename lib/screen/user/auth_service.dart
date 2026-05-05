import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

enum UserRole { student, admin, superAdmin }

class UserSession {
  final String uid;
  final String name;
  final String email;
  final UserRole role;

  const UserSession({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });
}

class AppSession {
  static UserSession? current;
  static void clear() => current = null;
}

class AuthService {
  static const String adminEmail = 'admin@gmail.com';
  static const String adminPassword = 'admin123';
  static const String superAdminEmail = 'super@gmail.com';
  static const String superAdminPassword = 'super123';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  FirebaseAuth get auth => _auth;

  Stream<UserSession?> get sessionChanges =>
      _auth.authStateChanges().asyncMap((user) async {
        if (user == null) {
          AppSession.clear();
          return null;
        }
        final session = await _restoreSession(user);
        AppSession.current = session;
        return session;
      });

  Future<UserSession?> restoreCurrentSession() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final session = await _restoreSession(user);
    AppSession.current = session;
    return session;
  }

  Future<UserSession> _restoreSession(User user) async {
    final userEmail = user.email?.trim() ?? '';
    final displayName = user.displayName ?? 'User';
    final doc = await _firestore.collection('users').doc(user.uid).get();

    if (doc.exists && doc.data() != null) {
      final data = doc.data()!;
      final storedRole = data['role'] as String?;
      final role = _roleFromValue(storedRole) ?? _roleFromEmail(userEmail);
      final name = data['name'] as String? ?? displayName;
      final email = data['email'] as String? ?? userEmail;

      await _updateUserProfile(
        uid: user.uid,
        name: name,
        email: email,
        role: role,
      );

      return UserSession(uid: user.uid, name: name, email: email, role: role);
    }

    final role = _roleFromEmail(userEmail);
    final session = UserSession(
      uid: user.uid,
      name: displayName,
      email: userEmail,
      role: role,
    );

    await _createUserProfile(
      uid: user.uid,
      name: displayName,
      email: userEmail,
      role: role,
    );

    return session;
  }

  UserRole _roleFromEmail(String email) {
    final normalized = email.toLowerCase();
    if (normalized == adminEmail) return UserRole.admin;
    if (normalized == superAdminEmail) return UserRole.superAdmin;
    return UserRole.student;
  }

  UserRole? _roleFromValue(String? value) {
    if (value == 'admin') return UserRole.admin;
    if (value == 'super') return UserRole.superAdmin;
    if (value == 'student') return UserRole.student;
    return null;
  }

  String _roleName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'admin';
      case UserRole.superAdmin:
        return 'super';
      case UserRole.student:
        return 'student';
    }
  }

  Future<void> _createUserProfile({
    required String uid,
    required String name,
    required String email,
    required UserRole role,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
      'role': _roleName(role),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _updateUserProfile({
    required String uid,
    required String name,
    required String email,
    required UserRole role,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
      'role': _roleName(role),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<UserSession> login({
    required String email,
    required String password,
    required UserRole selectedRole,
  }) {
    return loginWithEmailPassword(
      email: email,
      password: password,
      selectedRole: selectedRole,
    );
  }

  Future<UserSession> signup({
    required String name,
    required String email,
    required String password,
  }) {
    return signUpStudent(name: name, email: email, password: password);
  }

  Future<void> forgotPassword(String email) {
    return sendPasswordResetEmail(email);
  }

  Future<void> logout() {
    return signOut();
  }

  Future<UserSession> signUpStudent({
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

    await _createUserProfile(
      uid: user.uid,
      name: name,
      email: email,
      role: UserRole.student,
    );

    final session = UserSession(
      uid: user.uid,
      name: name,
      email: email,
      role: UserRole.student,
    );

    AppSession.current = session;
    return session;
  }

  Future<UserSession> loginWithEmailPassword({
    required String email,
    required String password,
    required UserRole selectedRole,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = cred.user!;
    final displayName = user.displayName ?? 'User';
    final userEmail = user.email ?? email;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final storedRole = doc.data()?['role'] as String?;
    final resolvedRole =
        _roleFromValue(storedRole) ?? _roleFromEmail(userEmail);

    if (selectedRole != resolvedRole) {
      await _auth.signOut();
      throw FirebaseAuthException(code: 'role-mismatch');
    }

    if (doc.exists && doc.data() != null) {
      await _updateUserProfile(
        uid: user.uid,
        name: displayName,
        email: userEmail,
        role: resolvedRole,
      );
    } else {
      await _createUserProfile(
        uid: user.uid,
        name: displayName,
        email: userEmail,
        role: resolvedRole,
      );
    }

    final session = UserSession(
      uid: user.uid,
      name: displayName,
      email: userEmail,
      role: resolvedRole,
    );

    AppSession.current = session;
    return session;
  }

  Future<UserSession> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(code: 'cancelled');
    }

    final googleAuth = await googleUser.authentication;

    final cred = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCred = await _auth.signInWithCredential(cred);
    final user = userCred.user!;
    final email = user.email?.trim() ?? '';
    final displayName = user.displayName ?? 'User';

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final role = doc.exists && doc.data() != null
        ? _roleFromValue(doc.data()!['role'] as String?) ?? UserRole.student
        : UserRole.student;

    if (doc.exists && doc.data() != null) {
      await _updateUserProfile(
        uid: user.uid,
        name: displayName,
        email: email,
        role: role,
      );
    } else {
      await _createUserProfile(
        uid: user.uid,
        name: displayName,
        email: email,
        role: UserRole.student,
      );
    }

    final session = UserSession(
      uid: user.uid,
      name: displayName,
      email: email,
      role: role,
    );

    AppSession.current = session;
    return session;
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  String roleErrorMessage([Object? error]) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
          return 'Invalid email or password';
        case 'user-not-found':
          return 'User not found';
        case 'email-already-in-use':
          return 'Email already in use';
        case 'invalid-email':
          return 'Enter a valid email address';
        case 'weak-password':
          return 'Password should be at least 6 characters';
        case 'role-mismatch':
          return 'Wrong role selected';
        case 'cancelled':
          return 'Google sign-in cancelled';
        default:
          return 'Something went wrong';
      }
    }

    return 'Something went wrong';
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
    AppSession.clear();
  }
}
