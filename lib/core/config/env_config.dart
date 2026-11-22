import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Zentraler Zugriff auf Environment-Variablen (aus `.env`).
///
/// Secrets liegen ausschließlich hier gebündelt, statt als verstreute
/// `dotenv.env['...']`-Zugriffe im Code (MASTER_SPEC.md Abschnitt 78).
class EnvConfig {
  const EnvConfig._();

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';

  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
}
