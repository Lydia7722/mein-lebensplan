import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

/// Minimales Nutzermodell, soweit für die Auth-Grundstruktur erforderlich.
///
/// Das vollständige `User`-Datenmodell (MASTER_SPEC.md Abschnitt 40, inkl.
/// `onboardingCompleted`, `subscriptionTier` etc.) entsteht erst mit den
/// Phasen, die diese Felder tatsächlich benötigen (Onboarding, Monetization).
class AppUser {
  const AppUser({required this.id, this.email, this.displayName});

  final String id;
  final String? email;
  final String? displayName;

  factory AppUser.fromSupabaseUser(supabase.User user) {
    return AppUser(
      id: user.id,
      email: user.email,
      displayName: user.userMetadata?['full_name'] as String?,
    );
  }
}
