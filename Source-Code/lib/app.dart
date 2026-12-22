import 'package:flutter/material.dart';

import 'config/app_constants.dart';
import 'screens/shell/app_shell.dart';
import 'themes/app_theme.dart';

/// Root Material 3 application widget for ParkSpot.
///
/// Manages light/dark [ThemeMode] locally until the shared `AppState` provider
/// is wired in Milestone M2.
class ParkSpotApp extends StatefulWidget {
  const ParkSpotApp({super.key});

  @override
  State<ParkSpotApp> createState() => _ParkSpotAppState();
}

class _ParkSpotAppState extends State<ParkSpotApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      final platformIsDark =
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark;
      final currentlyDark = _themeMode == ThemeMode.dark ||
          (_themeMode == ThemeMode.system && platformIsDark);
      _themeMode = currentlyDark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AppShell(
        themeMode: _themeMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
