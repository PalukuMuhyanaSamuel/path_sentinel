import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_sentinel/features/data/repositories/scan_repository_impl.dart';
import 'package:path_sentinel/features/data/services/local_file_system_service.dart';
import 'package:path_sentinel/features/domain/entities/scan_report.dart';
import 'package:path_sentinel/features/domain/entities/signature.dart';
import 'package:path_sentinel/utils/exceptions.dart';
import 'package:path_sentinel/utils/result.dart';
import 'package:path_sentinel/utils/signature.dart';

import '../../helpers/fakes.dart';

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('path_sentinel_test_'));
  tearDown(() => root.deleteSync(recursive: true));

  void make(List<String> dirs, [List<String> files = const []]) {
    for (final d in dirs) {
      Directory('${root.path}${Platform.pathSeparator}$d').createSync();
    }
    for (final f in files) {
      File('${root.path}${Platform.pathSeparator}$f').writeAsStringSync('x');
    }
  }

  test('lit uniquement la racine, sans descendre dans les sous-dossiers', () async {
    make(['bin', 'conf']);
    Directory('${root.path}${Platform.pathSeparator}bin${Platform.pathSeparator}profond').createSync();

    final names = await LocalFileSystemService().readRootEntries(path: root.path);

    expect(names..sort(), ['bin', 'conf']);
  });

  test('dossier introuvable : ServerException', () {
    expect(
      LocalFileSystemService().readRootEntries(path: '${root.path}_absent'),
      throwsA(isA<ServerException>()),
    );
  });

  test('bout en bout sur un vrai dossier : verdict CRITICAL', () async {
    make(['locale', 'lua', 'plugins', 'skins'], ['Thumbs.db', 'cache.tmp']);
    const tree = 'locale|&|lua|&|plugins|&|skins';
    final db = FakeLocalDb()
      ..knownSignature = Signature(
        software: 'Logiciel test',
        severity: 'CRITICAL',
        cve: 'CVE-2099-00001',
        description: 'd',
        remediation: 'r',
        normalizedTree: tree,
        structureHash: structureHash(tree),
      );
    final repo = ScanRepositoryImpl(fileSystemService: LocalFileSystemService(), localDbService: db);

    final r = await repo.scan(path: root.path);

    final scan = (r as Success<ScanReport>).value!;
    expect(scan.severity, 'CRITICAL');
    expect(scan.normalizedTree, tree); // Thumbs.db et .tmp exclus
  });
}
