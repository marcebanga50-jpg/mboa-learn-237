import 'package:supabase_flutter/supabase_flutter.dart';

class MboaSupabaseConfig {
  static const url = String.fromEnvironment('MBOA_SUPABASE_URL');
  static const publishableKey = String.fromEnvironment('MBOA_SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured => url.startsWith('https://') && publishableKey.isNotEmpty;
}

class MboaAuthService {
  MboaAuthService._();
  static final MboaAuthService instance = MboaAuthService._();

  SupabaseClient get client => Supabase.instance.client;
  User? get currentUser => client.auth.currentUser;
  bool get isSignedIn => currentUser != null;
  bool get isPlatformAdmin =>
      currentUser?.appMetadata['role'] == 'platform_admin';

  Future<void> signIn(String email, String password) async {
    await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    if (!isPlatformAdmin) {
      await client.auth.signOut();
      throw const MboaAdminAccessException(
        'Ce compte ne possède pas le rôle administrateur de la plateforme.',
      );
    }
  }

  static const passwordResetRedirect = 'mboalearn237://login-callback';

  Future<void> sendPasswordReset(String email) async {
    await client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: passwordResetRedirect,
    );
  }

  Future<void> updatePassword(String password) async {
    await client.auth.updateUser(UserAttributes(password: password));
  }

  Future<void> signOut() => client.auth.signOut();
}

class MboaAdminAccessException implements Exception {
  final String message;
  const MboaAdminAccessException(this.message);
  @override
  String toString() => message;
}
