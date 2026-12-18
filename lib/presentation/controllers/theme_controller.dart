import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController with WidgetsBindingObserver {
  ThemeController._();
  static final _observer = ThemeController._();
  static const preferenceKey = 'utp_theme_mode';
  static final mode = ValueNotifier<ThemeMode>(ThemeMode.system);
  // Resolved brightness, also used by the semantic color tokens.
  static final isDarkMode = ValueNotifier<bool>(false);

  static Future<void> init() async {
    WidgetsBinding.instance.removeObserver(_observer);
    WidgetsBinding.instance.addObserver(_observer);
    var selection = ThemeMode.system;
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(preferenceKey);
      if (stored == 'light') selection = ThemeMode.light;
      if (stored == 'dark') selection = ThemeMode.dark;
      // Preserve a previous explicit selection when upgrading the app.
      if (stored == null && prefs.containsKey('utp_is_dark_mode')) {
        selection = prefs.getBool('utp_is_dark_mode') == true
            ? ThemeMode.dark
            : ThemeMode.light;
        await prefs.setString(preferenceKey, selection.name);
      }
    } catch (_) {}
    _apply(selection);
  }

  static Future<void> setMode(ThemeMode selection) async {
    _apply(selection);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(preferenceKey, selection.name);
    } catch (_) {}
  }

  static void _apply(ThemeMode selection) {
    final dark =
        selection == ThemeMode.dark ||
        (selection == ThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);
    isDarkMode.value = dark;
    mode.value = selection;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
    );
  }

  @override
  void didChangePlatformBrightness() => _apply(mode.value);

  static Future<void> toggle() =>
      setMode(isDarkMode.value ? ThemeMode.light : ThemeMode.dark);
}
