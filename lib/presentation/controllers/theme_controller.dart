import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController {
  static const String _key = "utp_is_dark_mode";
  static final ValueNotifier<bool> isDarkMode = ValueNotifier<bool>(false);

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      isDarkMode.value = prefs.getBool(_key) ?? false;
      _updateSystemOverlay(isDarkMode.value);
    } catch (_) {}
  }

  static Future<void> toggle() async {
    HapticFeedback.lightImpact();
    isDarkMode.value = !isDarkMode.value;
    _updateSystemOverlay(isDarkMode.value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, isDarkMode.value);
    } catch (_) {}
  }

  static void _updateSystemOverlay(bool dark) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
    );
  }
}
