import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:labor_connector/l10n/app_localizations.dart';
import '../../core/providers/language_provider.dart';
import 'auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _pinController = TextEditingController();

  void _showPinDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Admin PIN'),
        content: TextField(
          controller: _pinController,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 4,
          decoration: const InputDecoration(hintText: 'Enter 4-digit PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final auth = Provider.of<AuthService>(context, listen: false);
              final success = await auth.loginAsAdmin(_pinController.text);
              if (mounted) {
                Navigator.pop(ctx);
                if (!success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid PIN')),
                  );
                }
              }
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final auth = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.language, size: 32),
                  onPressed: () {
                    final newLocale = languageProvider.locale.languageCode == 'en'
                        ? const Locale('hi')
                        : const Locale('en');
                    languageProvider.setLocale(newLocale);
                  },
                ),
              ),
              const Spacer(),
              const Icon(Icons.handshake, size: 80, color: Colors.blueAccent),
              const SizedBox(height: 24),
              Text(
                l10n.appName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 48),
              
              // Worker Button (Now App Viewer)
              SizedBox(
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: () => auth.loginAsViewer(),
                  icon: const Icon(Icons.visibility),
                  label: const Text("Use in Viewer Mode"), // Using English for simplicity as logic changed
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              SizedBox(
                height: 60,
                child: Row(
                  children: [
                     Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showPinDialog(context),
                        icon: const Icon(Icons.admin_panel_settings),
                        label: const Text("Admin Login"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: const BoxDecoration(
                        color: Colors.blueAccent,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.fingerprint, color: Colors.white),
                        onPressed: () async {
                           final auth = Provider.of<AuthService>(context, listen: false);
                           await auth.authenticateWithBiometrics();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
