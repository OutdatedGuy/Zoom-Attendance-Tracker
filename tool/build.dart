import 'dart:ffi';
import 'dart:io';

Future<void> main(List<String> args) async {
  const validTargets = {'android', 'ios', 'macos', 'web', 'windows'};
  const executableName = 'AttendanceTrackerForZoom';

  if (args.isEmpty || !validTargets.contains(args.first.toLowerCase())) {
    stderr.writeln(
      'Usage: dart run tool/build.dart [${validTargets.join('|')}]',
    );
    exit(1);
  }

  final target = args.first.toLowerCase();

  // Fail early if the current OS cannot compile the requested target
  if ((target == 'ios' || target == 'macos') && !Platform.isMacOS) {
    stderr.writeln('Error: $target builds require macOS with Xcode.');
    exit(1);
  }
  if (target == 'windows' && !Platform.isWindows) {
    stderr.writeln('Error: Windows builds require Windows.');
    exit(1);
  }

  final obfuscationFlags = [
    '--obfuscate',
    '--split-debug-info=build/obfuscation-debug-symbols/$target',
  ];

  final version = readPubspecVersion();

  // Common prep steps
  await run('flutter', const ['clean']);
  await run('flutter', const ['pub', 'get']);

  switch (target) {
    case 'android':
      await run('flutter', ['build', 'appbundle', ...obfuscationFlags]);
      copyFile(
        'build/app/outputs/bundle/release/app-release.aab',
        'new-version/$target/$executableName-v$version.aab',
      );
      await zipSymbols(target);
      await openFolder('new-version/$target');

    case 'ios':
      await run('xcodebuild', const [
        '-resolvePackageDependencies',
        '-workspace',
        'ios/Runner.xcworkspace',
        '-scheme',
        'Runner',
      ]);
      await run('xcodebuild', const [
        '-resolvePackageDependencies',
        '-project',
        'ios/Runner.xcodeproj',
        '-scheme',
        'Runner',
      ]);
      await run('flutter', ['build', 'ipa', ...obfuscationFlags]);
      copyFile(
        'build/$target/ipa/zoom_tracker.ipa',
        'new-version/$target/$executableName-v$version.ipa',
      );
      await zipSymbols(target);
      await openFolder('new-version/$target');

    case 'macos':
      await run('xcodebuild', const [
        '-resolvePackageDependencies',
        '-workspace',
        'macos/Runner.xcworkspace',
        '-scheme',
        'Runner',
      ]);
      await run('xcodebuild', const [
        '-resolvePackageDependencies',
        '-project',
        'macos/Runner.xcodeproj',
        '-scheme',
        'Runner',
      ]);
      await run('flutter', ['build', 'macos', ...obfuscationFlags]);
      await zipSymbols(target);

    case 'web':
      await run('flutter', const [
        'build',
        'web',
        '--wasm',
        '--web-content-hash',
      ]);

      // Cross-platform replacement for: sed -i '' ... build/web/version.json
      final versionFile = File('build/web/version.json');
      final updated = versionFile.readAsStringSync().replaceAll(
        '"app_name":"attendance_tracker"',
        '"app_name":"Attendance Tracker for Zoom"',
      );
      versionFile.writeAsStringSync(updated);

      final outDir = Directory('new-version/web');
      if (outDir.existsSync()) outDir.deleteSync(recursive: true);
      copyDirectory(Directory('build/web'), outDir);
      await openFolder('new-version');

    case 'windows':
      await run('flutter', ['build', 'windows', ...obfuscationFlags]);
      final architecture = Abi.current() == Abi.windowsArm64 ? 'arm64' : 'x64';
      await run('dart', [
        'run',
        'msix:create',
        '--architecture',
        architecture,
        '--version',
        toMsixVersion(version),
        '--output-name',
        '$executableName-$architecture-v$version',
      ]);
      await zipSymbols(target, archSuffix: architecture);
      await openFolder('new-version/$target');
  }
}

Future<void> zipSymbols(String target, {String? archSuffix}) async {
  final symbolsDir = Directory('build/obfuscation-debug-symbols/$target');
  if (!symbolsDir.existsSync() || symbolsDir.listSync().isEmpty) {
    stderr.writeln(
      'Error: No obfuscation symbols found at ${symbolsDir.path}.',
    );
    exit(1);
  }

  final outDir = Directory('new-version/$target');
  outDir.createSync(recursive: true);

  final suffix = archSuffix == null ? '' : '-$archSuffix';
  final zipFile = File(
    '${outDir.path}${Platform.pathSeparator}obfuscation-debug-symbols$suffix.zip',
  );
  if (zipFile.existsSync()) {
    zipFile.deleteSync();
  }

  final absZipPath = zipFile.absolute.path;
  stdout.writeln('\n> Zipping ${symbolsDir.path} -> ${zipFile.path}');

  final ProcessResult result;
  if (Platform.isWindows) {
    result = await Process.run('powershell', [
      '-NoProfile',
      '-Command',
      'Compress-Archive -Path * -DestinationPath "$absZipPath" -Force',
    ], workingDirectory: symbolsDir.path);
  } else {
    result = await Process.run('zip', [
      '-r',
      '-q',
      absZipPath,
      '.',
    ], workingDirectory: symbolsDir.path);
  }

  if (result.exitCode != 0) {
    stderr.writeln('Failed to zip symbols: ${result.stderr}');
    exit(result.exitCode);
  }
}

String readPubspecVersion() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final match = RegExp(
    r'^version:\s*([^\s#]+)',
    multiLine: true,
  ).firstMatch(pubspec);
  if (match == null) {
    stderr.writeln('Error: Could not find version in pubspec.yaml.');
    exit(1);
  }
  return match.group(1)!.split('+').first;
}

String toMsixVersion(String version) {
  final parts = version.split('.');
  while (parts.length < 3) {
    parts.add('0');
  }
  return '${parts.take(3).join('.')}.0';
}

Future<void> run(String executable, List<String> args) async {
  stdout.writeln('\n> $executable ${args.join(' ')}');
  final process = await Process.start(
    executable,
    args,
    mode: ProcessStartMode.inheritStdio,
    // Needed on Windows so Dart resolves .bat/.cmd shims like flutter.bat
    runInShell: Platform.isWindows,
  );
  final exitCode = await process.exitCode;
  if (exitCode != 0) {
    stderr.writeln('Command failed with exit code $exitCode');
    exit(exitCode);
  }
}

void copyFile(String sourcePath, String destPath) {
  final destFile = File(destPath);
  destFile.parent.createSync(recursive: true);
  File(sourcePath).copySync(destPath);
}

void copyDirectory(Directory source, Directory destination) {
  destination.createSync(recursive: true);
  for (final entity in source.listSync()) {
    final name = entity.uri.pathSegments.where((s) => s.isNotEmpty).last;
    final newPath = '${destination.path}${Platform.pathSeparator}$name';
    if (entity is Directory) {
      copyDirectory(entity, Directory(newPath));
    } else if (entity is File) {
      entity.copySync(newPath);
    }
  }
}

Future<void> openFolder(String path) async {
  final dir = Directory(path);
  if (!dir.existsSync()) return;

  final nativePath = dir.absolute.path.replaceAll('/', Platform.pathSeparator);
  if (Platform.isMacOS) {
    await Process.run('open', [nativePath]);
  } else if (Platform.isWindows) {
    await Process.run('explorer', [nativePath]);
  } else if (Platform.isLinux) {
    await Process.run('xdg-open', [nativePath]);
  }
}
