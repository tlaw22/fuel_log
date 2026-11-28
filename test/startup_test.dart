import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuel_log/startup.dart';

void main() {
  late Directory root;
  late Directory current;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('fuel_hog_log_test_');
    current = await Directory('${root.path}${Platform.pathSeparator}FuelHogLog')
        .create();
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  for (final legacyName in ['FuelLog', 'fuel_log']) {
    test('migrates $legacyName preferences without removing the original',
        () async {
      final oldDir =
          await Directory('${root.path}${Platform.pathSeparator}$legacyName')
              .create();
      final oldFile = File(
          '${oldDir.path}${Platform.pathSeparator}shared_preferences.json');
      await oldFile.writeAsString('{"flutter.fuel_entries_v1":"saved"}');

      await migrateLegacyPreferences(current, legacyName);
      final newFile = File(
          '${current.path}${Platform.pathSeparator}shared_preferences.json');
      expect(await newFile.readAsString(), await oldFile.readAsString());
      expect(await oldFile.exists(), isTrue);

      await newFile.writeAsString('{"new":"data"}');
      await migrateLegacyPreferences(current, legacyName);
      expect(await newFile.readAsString(), '{"new":"data"}');
    });
  }

  test('does not create preferences if there is no previous data', () async {
    await migrateLegacyPreferences(current, 'FuelLog');
    expect(await current.list().toList(), isEmpty);
  });

  test('reports filesystem failures rather than losing old preferences',
      () async {
    final oldDir =
        await Directory('${root.path}${Platform.pathSeparator}FuelLog')
            .create();
    final oldFile =
        File('${oldDir.path}${Platform.pathSeparator}shared_preferences.json');
    await oldFile.writeAsString('saved');
    await current.delete();

    await expectLater(migrateLegacyPreferences(current, 'FuelLog'),
        throwsA(isA<FileSystemException>()));
    expect(await oldFile.readAsString(), 'saved');
  });
}
