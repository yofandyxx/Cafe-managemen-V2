import 'package:flutter/foundation.dart';

/// Debug helper untuk menampilkan log dengan format yang rapi
class DebugHelper {
  static bool isDebugMode = kDebugMode;
  
  /// Menampilkan log dengan timestamp
  static void log(String message, {String tag = 'APP'}) {
    if (isDebugMode) {
      final timestamp = DateTime.now().toString().substring(11, 19);
      debugPrint('[$timestamp] [$tag] $message');
    }
  }
  
  /// Menampilkan log error
  static void error(String message, {String tag = 'ERROR'}) {
    if (isDebugMode) {
      final timestamp = DateTime.now().toString().substring(11, 19);
      debugPrint('\x1B[31m[$timestamp] [$tag] $message\x1B[0m'); // Red color
    }
  }
  
  /// Menampilkan log success
  static void success(String message, {String tag = 'SUCCESS'}) {
    if (isDebugMode) {
      final timestamp = DateTime.now().toString().substring(11, 19);
      debugPrint('\x1B[32m[$timestamp] [$tag] $message\x1B[0m'); // Green color
    }
  }
  
  /// Menampilkan log warning
  static void warning(String message, {String tag = 'WARNING'}) {
    if (isDebugMode) {
      final timestamp = DateTime.now().toString().substring(11, 19);
      debugPrint('\x1B[33m[$timestamp] [$tag] $message\x1B[0m'); // Yellow color
    }
  }
  
  /// Menampilkan separator
  static void separator() {
    if (isDebugMode) {
      debugPrint('═' * 60);
    }
  }
  
  /// Menampilkan header section
  static void section(String title) {
    if (isDebugMode) {
      separator();
      debugPrint('📌 $title');
      separator();
    }
  }
}