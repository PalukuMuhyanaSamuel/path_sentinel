import 'package:path_sentinel/features/data/services/file_system_service.dart';
import 'package:path_sentinel/features/data/services/local_db_service.dart';
import 'package:path_sentinel/features/data/services/remote_db_service.dart';
import 'package:path_sentinel/features/domain/entities/scan_report.dart';
import 'package:path_sentinel/features/domain/entities/signature.dart';
import 'package:path_sentinel/features/domain/repositories/history_repository.dart';
import 'package:path_sentinel/utils/exceptions.dart';
import 'package:path_sentinel/utils/result.dart';
import 'package:path_sentinel/utils/state_notifier.dart';

ScanReport report({int id = 0, String path = 'C:\\Test'}) =>
    ScanReport(id: id, path: path, date: DateTime(2026, 12, 12), normalizedTree: 'a|&|b', structureHash: 'h');

/// Attend la fin d'un execute() (qui est asynchrone et ne renvoie rien).
Future<void> settle(StateNotifier vm) async {
  do {
    await Future<void>.delayed(Duration.zero);
  } while (vm.running);
}

class FakeFileSystem implements FileSystemService {
  List<String> names = [];
  ServerException? error;

  @override
  Future<List<String>> readRootEntries({String path = ''}) async {
    if (error != null) throw error!;
    return names;
  }
}

class FakeRemote implements RemoteDbService {
  List<Signature> signatures = [];
  ServerException? error;

  @override
  Future<List<Signature>> readSignatures() async {
    if (error != null) throw error!;
    return signatures;
  }
}

class FakeLocalDb implements LocalDbService {
  Signature? knownSignature;
  bool failInsertScan = false;
  final inserted = <ScanReport>[];
  final settings = <String, String>{};
  List<Signature>? replaced;

  @override
  Future<Signature?> findSignatureByHash({String hash = ''}) async =>
      knownSignature?.structureHash == hash ? knownSignature : null;

  @override
  Future<int> countSignatures() async => replaced?.length ?? 0;

  @override
  Future<void> insertScan({required ScanReport report}) async {
    if (failInsertScan) throw ServerException(reason: 'disque plein');
    inserted.add(report);
  }

  @override
  Future<List<ScanReport>> readScans() async => inserted;

  @override
  Future<void> deleteScan({required int id}) async {}

  @override
  Future<void> clearScans() async {}

  @override
  Future<String?> readSetting({required String key}) async => settings[key];

  @override
  Future<void> writeSetting({required String key, required String value}) async =>
      settings[key] = value;

  @override
  Future<String> databasePath() async => 'C:\\fake\\path_sentinel.db';

  @override
  Future<void> replaceSignatures({required List<Signature> signatures}) async =>
      replaced = signatures;
}

class FakeHistoryRepository implements HistoryRepository {
  List<ScanReport> scans = [];
  bool fail = false;

  @override
  FutureResult<List<ScanReport>> readScans() async =>
      fail ? Error(reason: 'lecture impossible') : Success(value: List.of(scans));

  @override
  FutureResult deleteScan({int id = 0}) async {
    scans.removeWhere((s) => s.id == id);
    return Success();
  }

  @override
  FutureResult clearScans() async {
    scans.clear();
    return Success();
  }
}

ScanReport vulnerableReport({int id = 0, String path = 'C:\\VLC'}) => ScanReport(
      id: id,
      path: path,
      date: DateTime(2026, 12, 12),
      normalizedTree: 'locale|&|lua|&|plugins|&|skins',
      structureHash: 'h',
      software: 'Test software 1.0',
      severity: 'CRITICAL',
      cve: 'CVE-2099-00001',
      description: 'Description',
      remediation: 'Fix',
    );

extension ReportDate on ScanReport {
  ScanReport copyDate(DateTime d) => ScanReport(
        id: id,
        path: path,
        date: d,
        normalizedTree: normalizedTree,
        structureHash: structureHash,
        software: software,
        severity: severity,
      );
}
