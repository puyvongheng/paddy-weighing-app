import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/services/app_shortcut_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Android App Shortcuts (long press on app icon)
  AppShortcutService.initialize();
  // Support both Portrait (បញ្ឈរ) and Landscape (ផ្ដេក) orientations across phone & tablet
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(
    const ProviderScope(
      child: RiceWeightApp(),
    ),
  );
}
