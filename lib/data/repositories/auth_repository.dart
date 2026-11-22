import '../models/app_user.dart';

/// Backend-unabhängiges Auth-Interface (ARCHITECTURE.md 5.3 / 11).
///
/// UI- und Feature-Code sprechen ausschließlich gegen dieses Interface,
/// nie direkt gegen den Supabase-Client — das hält den Backend-Wechsel
/// aus DECISIONS.md ADR-002 möglich und macht Auth-Zustände in Tests
/// ohne echte Supabase-Verbindung austauschbar.
abstract class AuthRepository {
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  /// Passwordloser E-Mail-Login. Ob Supabase dabei einen Magic Link oder
  /// einen OTP-Code versendet, ist Projektkonfiguration auf Supabase-Seite,
  /// nicht Teil dieses Interfaces — der genaue Mechanismus ist laut
  /// DECISIONS.md ADR-009 ohnehin noch bewusst offen.
  Future<void> signInWithEmailOtp(String email);

  Future<void> signInWithApple();

  Future<void> signInWithGoogle();

  Future<void> signOut();
}
