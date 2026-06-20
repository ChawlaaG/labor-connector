import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:labor_connector/l10n/app_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/providers/language_provider.dart';
import 'features/auth/auth_service.dart';
import 'features/auth/login_screen.dart';
import 'features/worker/home_screen.dart';
import 'features/admin/admin_dashboard.dart';
import 'core/database/app_database.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        Provider(create: (_) => AppDatabase()),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Labor Connector',
      theme: AppTheme.lightTheme,
      locale: languageProvider.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'), // English
        Locale('hi'), // Hindi
      ],
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    if (authService.userType == UserType.none) {
      return const LoginScreen();
    } else if (authService.userType == UserType.viewer) {
      return const WorkerHomeScreen();
    } else {
      return const AdminDashboard();
    }
  }
}
