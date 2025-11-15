class AuthService {
  /// Demo sign-in: returns true for the demo credentials
  /// email: test@test.com
  /// password: password
  static Future<bool> signIn(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (email == 'test@test.com' && password == 'password') return true;
    return false;
  }

  /// Demo sign-up: accepts the request and returns true after a short delay.
  /// In a real app replace this with an API call that creates the user.
  static Future<bool> signUp(String name, String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (email.isEmpty || password.length < 6) return false;
    return true;
  }

  /// Demo sign-out: clears local session (no-op for demo) and returns when done.
  static Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 200));
    // In a real app clear tokens / session here.
    return;
  }
}
