// Dart Packages
import 'dart:io';

// Flutter Packages
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

// Third Party Packages
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:window_manager/window_manager.dart';

// Pages
import 'package:attendance_tracker/pages/HomePage/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.remove();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    WindowManager.instance.getCurrent()
      ?..minimumSize = const Size(320, 480).toNative()
      ..contentSize = const Size(800, 660).toNative();
  }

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
