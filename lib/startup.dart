// Preserves desktop preferences when the application is renamed.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

Future<void> startFuelHogLog(Widget app) async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      final directory = await getApplicationSupportDirectory();
      await migrateLegacyPreferences(
          directory, Platform.isWindows ? 'FuelLog' : 'fuel_log');
    }
  } on FileSystemException catch (error) {
    _showStartupError(error);
    return;
  } on MissingPlatformDirectoryException catch (error) {
    _showStartupError(error);
    return;
  }
  runApp(app);
}

void _showStartupError(Object error) {
  FlutterError.reportError(FlutterErrorDetails(
    exception: error,
    library: 'FuelHogLog startup',
    context: ErrorDescription('while restoring saved preferences'),
  ));
  runApp(MaterialApp(
    title: 'FuelHogLog',
    home: Scaffold(
      body: Center(
        child: Text(
          'Could not load saved FuelHogLog data. '
          'Please check file access and restart the app.\n$error',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  ));
}

@visibleForTesting
Future<void> migrateLegacyPreferences(
    Directory currentDirectory, String legacyDirectoryName) async {
  final separator = Platform.pathSeparator;
  final current =
      File('${currentDirectory.path}${separator}shared_preferences.json');
  final legacy = File('${currentDirectory.parent.path}$separator'
      '$legacyDirectoryName${separator}shared_preferences.json');
  if (await current.exists() || !await legacy.exists()) return;

  final temporaryDirectory =
      await currentDirectory.createTemp('.preferences-migration-');
  final temporary =
      File('${temporaryDirectory.path}${separator}shared_preferences.json');
  try {
    await legacy.copy(temporary.path);
    if (!await current.exists()) await temporary.rename(current.path);
  } finally {
    if (await temporary.exists()) await temporary.delete();
    await temporaryDirectory.delete();
  }
}
