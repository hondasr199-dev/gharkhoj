import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Backend credentials are injected at build time:
///
///   flutter run \
///     --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=yyy
///
/// Without them the app runs fully on mock data (README §2).
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

/// True when backend credentials were provided at build time.
final bool kUsingSupabase =
    supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kUsingSupabase) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
    // TODO(sprint 1): deferred init per spec §9 (performance budget):
    // Firebase/FCM, Sentry and Drift should start AFTER the first frame.
  }
}
