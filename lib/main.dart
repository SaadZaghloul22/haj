import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme.dart';
import 'l10n/lang.dart';
import 'screens/home_screen.dart';
import 'services/store_prompts.dart';
import 'state/hajj_state.dart';

final navigatorKey = GlobalKey<NavigatorState>();
final messengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  for (final c in L.codes) {
    await initializeDateFormatting(c);
  }
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final prefs = await SharedPreferences.getInstance();
  // installed before languages were added: keep Arabic
  final existing = prefs.getKeys().isNotEmpty && prefs.getString('app_lang') == null;
  await StorePrompts.init(prefs);
  runApp(ChangeNotifierProvider(create: (_) => HajjController(prefs, existing: existing), child: const HajjApp()));
  // Play in-app update: downloads a newer version in the background and offers a restart.
  WidgetsBinding.instance.addPostFrameCallback(
      (_) => StorePrompts.checkUpdate(messengerKey, readyText: t('update_ready'), restartText: t('update_restart')));
}

class HajjApp extends StatelessWidget {
  const HajjApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select<HajjController, int>((s) => s.themeMode);
    final lang = context.select<HajjController, String>((s) => s.lang);
    return MaterialApp(
      // a new language rebuilds every screen from the start
      key: ValueKey(lang),
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      title: t('app_name'),
      debugShowCheckedModeBanner: false,
      theme: HajjTheme.light(),
      darkTheme: HajjTheme.dark(),
      themeMode: const [ThemeMode.system, ThemeMode.light, ThemeMode.dark][mode.clamp(0, 2)],
      locale: Locale(lang),
      supportedLocales: [for (final c in L.codes) Locale(c)],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomeScreen(),
    );
  }
}
