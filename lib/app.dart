import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suuqsade/config/theme.dart';
import 'package:suuqsade/l10n/app_localizations.dart';
import 'package:suuqsade/providers/auth_provider.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/router/app_router.dart';
import 'package:suuqsade/services/notification_watcher.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final appLocale = ref.watch(localeProvider);
    final materialLocale = AppLocalizations.materialLocaleFor(appLocale);
    final router = ref.watch(routerProvider);

    if (!auth.isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        theme: AppTheme.light(),
        locale: materialLocale,
        supportedLocales: AppLocalizations.materialSupportedLocales,
        localeListResolutionCallback: (deviceLocales, supportedLocales) => materialLocale,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          backgroundColor: const Color(0xFF431475),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLogoMark(size: 72),
                const SizedBox(height: 24),
                const CircularProgressIndicator(color: Colors.white),
              ],
            ),
          ),
        ),
      );
    }

    return NotificationWatcher(
      child: MaterialApp.router(
        title: 'Suuqsade',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        theme: AppTheme.light(),
        locale: materialLocale,
        supportedLocales: AppLocalizations.materialSupportedLocales,
        localeListResolutionCallback: (deviceLocales, supportedLocales) => materialLocale,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    );
  }
}
