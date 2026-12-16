import 'package:path_sentinel/config/service_locator.dart';
import 'package:path_sentinel/features/domain/entities/app_settings.dart';
import 'package:path_sentinel/features/domain/entities/db_info.dart';
import 'package:path_sentinel/features/domain/entities/scan_report.dart';
import 'package:path_sentinel/features/domain/entities/sync_report.dart';
import 'package:path_sentinel/features/domain/repositories/scan_repository.dart';
import 'package:path_sentinel/features/domain/repositories/settings_repository.dart';
import 'package:path_sentinel/features/domain/repositories/signature_repository.dart';
import 'package:path_sentinel/features/ui/pages/history/history_page_view_model.dart';
import 'package:path_sentinel/features/ui/pages/scan/scan_page_view_model.dart';
import 'package:path_sentinel/features/ui/pages/settings/settings_page_view_model.dart';
import 'package:path_sentinel/features/ui/pages/sync/sync_view_model.dart';
import 'package:path_sentinel/utils/result.dart';

import 'fakes.dart';

/// Analyse factice : un chemin contenant « vlc » est vulnérable ; l'analyse alimente l'historique.
class FakeScanRepository implements ScanRepository {
  final FakeHistoryRepository history;
  bool fail = false;

  FakeScanRepository(this.history);

  @override
  FutureResult<ScanReport> scan({String path = ''}) async {
    if (fail) return Error(reason: 'Folder not found: $path');
    final r = path.toLowerCase().contains('vlc')
        ? vulnerableReport(id: history.scans.length + 1, path: path)
        : report(id: history.scans.length + 1, path: path);
    history.scans.insert(0, r);
    return Success(value: r);
  }
}

class FakeSettingsRepository implements SettingsRepository {
  AppSettings settings = const AppSettings();
  AppSettings? saved;

  @override
  FutureResult<AppSettings> readSettings() async => Success(value: settings);

  @override
  FutureResult saveSettings({AppSettings settings = const AppSettings()}) async {
    saved = settings;
    return Success();
  }

  @override
  FutureResult<DbInfo> readDbInfo() async =>
      Success(value: const DbInfo(path: 'C:\\fake\\path_sentinel.db', signatureCount: 2));
}

class FakeSignatureRepository implements SignatureRepository {
  bool fail = false;

  @override
  FutureResult<SyncReport> sync() async => fail
      ? Error(reason: 'Server unreachable')
      : Success(value: const SyncReport(imported: 2, skipped: 0));
}

class Harness {
  final history = FakeHistoryRepository();
  final settings = FakeSettingsRepository();
  final signatures = FakeSignatureRepository();
  late final scan = FakeScanRepository(history);

  late final scanModel = ScanPageViewModel(repository: scan);
  late final historyModel = HistoryPageViewModel(repository: history);
  late final settingsModel = SettingsPageViewModel(repository: settings);
  late final syncModel = SyncViewModel(repository: signatures);
}

/// Remplace les services réels (SQLite, Supabase) par des faux dans GetIt.
Future<Harness> registerFakes() async {
  await sl.reset();
  final h = Harness();
  sl.registerSingleton<ScanPageViewModel>(h.scanModel);
  sl.registerSingleton<HistoryPageViewModel>(h.historyModel);
  sl.registerSingleton<SettingsPageViewModel>(h.settingsModel);
  sl.registerSingleton<SyncViewModel>(h.syncModel);
  return h;
}
