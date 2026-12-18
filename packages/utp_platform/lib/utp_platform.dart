import 'package:flutter/services.dart';

class UtpPlatform {
  static const channel = MethodChannel('pa.ac.utp/secure_credentials');
  static Future<String?> read(String key) =>
      channel.invokeMethod<String>('read', {'key': key});
  static Future<void> write(String key, String? value) =>
      channel.invokeMethod<void>('write', {'key': key, 'value': value});
  static Future<bool> compareAndWrite(
    String key,
    String expected,
    String value,
  ) async =>
      await channel.invokeMethod<bool>('compareAndWrite', {
        'key': key,
        'expected': expected,
        'value': value,
      }) ??
      false;
}
