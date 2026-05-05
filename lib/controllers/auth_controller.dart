import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthController {
  final AuthService _service = AuthService();

  Stream get authChanges => _service.authStateChanges;

  Future<AppUser> signUp(String name, String email, String password) =>
      _service.signUp(name: name, email: email, password: password);

  Future<AppUser> signInEmail(String email, String password) =>
      _service.signInWithEmail(email: email, password: password);

  Future<AppUser> signInGoogle() => _service.signInWithGoogle();

  Future<void> signOut() => _service.signOut();
}
