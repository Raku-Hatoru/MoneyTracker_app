import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/notifications/fcm_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/bauhaus_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const BauhausFinanceApp(),
    ),
  );
}

class BauhausFinanceApp extends ConsumerStatefulWidget {
  const BauhausFinanceApp({super.key});

  @override
  ConsumerState<BauhausFinanceApp> createState() => _BauhausFinanceAppState();
}

class _BauhausFinanceAppState extends ConsumerState<BauhausFinanceApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(fcmServiceProvider).initializeSafely());
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'KRONO Bauhaus Finance',
      debugShowCheckedModeBanner: false,
      theme: BauhausTheme.light,
      darkTheme: BauhausTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
