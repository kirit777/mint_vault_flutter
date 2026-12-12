import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/l10n/app_localizations.dart';
import 'core/l10n/supported_languages.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'state/vault_controller.dart';

class MintVaultApp extends StatelessWidget {
  const MintVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<VaultController>(
      create: (_) => VaultController()..initialize(),
      child: Consumer<VaultController>(
        builder: (context, ctrl, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            locale: ctrl.locale,
            supportedLocales: SupportedLanguages.locales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}