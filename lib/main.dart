import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'pages/HomePage/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    WindowManager.instance.getCurrent()
      ?..minimumSize = const Size(320, 480).toNative()
      ..contentSize = const Size(800, 660).toNative();
  }

  if (kIsWeb) FlutterNativeSplash.remove();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Attendance Tracker',
      theme: _getThemeData(),
      darkTheme: _getThemeData(brightness: Brightness.dark),
      home: const HomePage(),
      builder: (_, child) {
        if (child == null) return const SizedBox.shrink();
        return MaterialUiCompatibilityBridge(child: child);
      },
    );
  }

  ThemeData _getThemeData({Brightness brightness = Brightness.light}) {
    return ThemeData(
      brightness: brightness,
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
