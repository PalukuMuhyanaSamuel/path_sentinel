import 'package:flutter_test/flutter_test.dart';
import 'package:path_sentinel/features/data/repositories/settings_repository_impl.dart';
import 'package:path_sentinel/features/domain/entities/app_settings.dart';
import 'package:path_sentinel/utils/result.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeLocalDb db;
  late SettingsRepositoryImpl repo;

  setUp(() {
    db = FakeLocalDb();
    repo = SettingsRepositoryImpl(localDbService: db);
  });

  Future<AppSettings> read() async =>
      ((await repo.readSettings()) as Success<AppSettings>).value!;

  test('valeurs par défaut : thème système, sync au démarrage', () async {
    final s = await read();
    expect(s.themeMode, 'system');
    expect(s.syncOnStartup, isTrue);
  });

  test('thème inconnu : retombe sur système', () async {
    db.settings['theme_mode'] = 'violet';
    expect((await read()).themeMode, 'system');
  });

  test('enregistre puis relit les réglages', () async {
    await repo.saveSettings(settings: const AppSettings(themeMode: 'dark', syncOnStartup: false));
    final s = await read();
    expect(s.themeMode, 'dark');
    expect(s.syncOnStartup, isFalse);
  });

  test('infos de la base : chemin, nombre, date de sync', () async {
    db.settings['last_sync'] = '2026-12-12T22:15:00.000';
    final info = ((await repo.readDbInfo()) as Success).value;
    expect(info.path, contains('path_sentinel.db'));
    expect(info.lastSync, DateTime(2026, 12, 12, 22, 15));
  });
}
