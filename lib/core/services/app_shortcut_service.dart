import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../app/router/app_router.dart';

/// Service to handle Android App Shortcuts (long press on app icon)
class AppShortcutService {
  static const MethodChannel _channel =
      MethodChannel('com.riceweight.rice_weight_manager/shortcuts');

  static void initialize() {
    // 1. Listen for incoming shortcuts while app is running in foreground or background
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onShortcut') {
        final route = call.arguments as String?;
        if (route != null && route.isNotEmpty) {
          _navigateTo(route);
        }
      }
    });

    // 2. Check if app was cold-started from a shortcut
    _channel.invokeMethod<String>('getInitialShortcut').then((route) {
      if (route != null && route.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 400), () {
          _navigateTo(route);
        });
      }
    }).catchError((e) {
      debugPrint('Error getting initial shortcut: $e');
    });
  }

  static void _navigateTo(String route) {
    debugPrint('AppShortcutService navigating to: $route');
    navigateToAppRoute(route);
  }
}

