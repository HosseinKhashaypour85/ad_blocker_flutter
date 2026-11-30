import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/storage/preferences_service.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/adblocker_repository.dart';
import 'presentation/bloc/blocklist/blocklist_bloc.dart';
import 'presentation/bloc/blocklist/blocklist_event.dart';
import 'presentation/bloc/report/report_bloc.dart';
import 'presentation/bloc/shield/shield_bloc.dart';
import 'presentation/bloc/shield/shield_event.dart';
import 'presentation/screens/main_shell_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize persistent storage and start every app session with the shield off.
  final prefsService = await PreferencesService.init();
  await prefsService.setShieldEnabled(false);

  // 2. Initialize API Client
  ApiClient().setBaseUrl(prefsService.apiBaseUrl);
  if (prefsService.adminApiKey != null) {
    ApiClient().setAdminApiKey(prefsService.adminApiKey);
  }

  // 3. Initialize Repositories
  final repository = AdBlockerRepository();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ShieldBloc(
            prefsService,
            repository,
          )..add(const LoadShieldStatusEvent()),
        ),
        BlocProvider(
          create: (_) => BlocklistBloc(
            repository,
            prefsService,
          )..add(const LoadBlocklistEvent()),
        ),
        BlocProvider(
          create: (_) => ReportBloc(
            repository,
          ),
        ),
      ],
      child: PayamBanApp(prefs: prefsService),
    ),
  );
}

class PayamBanApp extends StatelessWidget {
  final PreferencesService prefs;

  const PayamBanApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,

      // Persian RTL Localization Configuration
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [
        Locale('fa', 'IR'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Theme Setup from Design System
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,

      home: prefs.isOnboardingCompleted
          ? MainShellScreen(prefs: prefs)
          : OnboardingScreen(prefs: prefs),
    );
  }
}
