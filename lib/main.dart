import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'pages/HomePage/home_page.dart';
import 'widgets/overlay_loader.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    final window = WindowManager.instance.getCurrent()
      ?..minimumSize = const Size(320, 480).toNative();

    if (!Platform.isMacOS) {
      window
        ?..contentSize = const Size(800, 660).toNative()
        ..center();
    }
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
      theme: ThemeData(
        brightness: .light,
        snackBarTheme: const SnackBarThemeData(behavior: .floating),
      ),
      darkTheme: ThemeData(
        brightness: .dark,
        snackBarTheme: const SnackBarThemeData(behavior: .floating),
      ),
      home: const HomePage(),
      builder: (_, child) {
        if (child == null) return const SizedBox.shrink();
        return MaterialUiCompatibilityBridge(
          child: OverlayLoader(child: child),
        );
      },
    );
  }
}
