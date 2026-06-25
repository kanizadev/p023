import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/config/app_config.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:p023/core/services/firebase_bootstrap.dart';
import 'package:p023/core/services/guest_user_service.dart';
import 'package:p023/core/theme/app_theme.dart';
import 'package:p023/routes/app_router.dart';
import 'package:p023/shared/providers/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.load();
  await FirebaseBootstrap.initialize();

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey, // ignore: deprecated_member_use
    );
  }

  final prefs = await SharedPreferences.getInstance();
  final guestId = await GuestUserService.getOrCreateId(prefs);

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        guestUserIdProvider.overrideWithValue(guestId),
      ],
      child: const CalorieAIApp(),
    ),
  );
}

class CalorieAIApp extends ConsumerWidget {
  const CalorieAIApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
