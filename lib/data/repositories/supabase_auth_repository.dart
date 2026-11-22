import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../models/app_user.dart';
import 'auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository({supabase.SupabaseClient? client})
    : _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;

  @override
  Stream<AppUser?> authStateChanges() {
    return _client.auth.onAuthStateChange.map((state) {
      final user = state.session?.user;
      return user == null ? null : AppUser.fromSupabaseUser(user);
    });
  }

  @override
  AppUser? get currentUser {
    final user = _client.auth.currentUser;
    return user == null ? null : AppUser.fromSupabaseUser(user);
  }

  @override
  Future<void> signInWithEmailOtp(String email) {
    return _client.auth.signInWithOtp(email: email);
  }

  @override
  Future<void> signInWithApple() {
    return _client.auth.signInWithOAuth(supabase.OAuthProvider.apple);
  }

  @override
  Future<void> signInWithGoogle() {
    return _client.auth.signInWithOAuth(supabase.OAuthProvider.google);
  }

  @override
  Future<void> signOut() {
    return _client.auth.signOut();
  }
}
