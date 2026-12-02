import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'features/home/home_screen.dart';

void main() => runApp(const StartRescueApp());

class StartRescueApp extends StatefulWidget {
  const StartRescueApp({super.key});
  @override
  State<StartRescueApp> createState() => _StartRescueAppState();
}

class _StartRescueAppState extends State<StartRescueApp> {
  ThemeMode _mode = ThemeMode.dark;
  Locale _locale = const Locale('pt');

  void _toggleTheme() =>
      setState(() => _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);

  void _changeLocale(Locale next) => setState(() => _locale = next);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StartRescue',
      themeMode: _mode,
      darkTheme: _buildTheme(Brightness.dark),
      theme: _buildTheme(Brightness.light),

      // Supported languages
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt'),
        Locale('en'),
        Locale('es'),
      ],
      locale: _locale,

      home: HomeScreen(
        onToggleTheme: _toggleTheme,
        onChangeLocale: _changeLocale,
      ),
    );
  }
}

ThemeData _buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF7C4DFF),
    brightness: brightness,
    surface: dark ? const Color(0xFF151D30) : const Color(0xFFFFFFFF),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF0B1020) : const Color(0xFFF3F5FA),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF0B1020) : const Color(0xFFF3F5FA),
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
