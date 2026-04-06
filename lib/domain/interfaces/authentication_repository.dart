abstract class AuthenticationRepository {
  Stream<String?> get authStateChanges;
  Future<void> signInWithGoogle();
  Future<void> signInWithEmailAndPassword(String email, String password);
  Future<void> signUpWithEmailAndPassword(String email, String password);
  Future<void> signOut();
  String? get currentUserId;
}
