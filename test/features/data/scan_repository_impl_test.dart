import 'package:flutter_test/flutter_test.dart';
import 'package:path_sentinel/features/data/repositories/scan_repository_impl.dart';
import 'package:path_sentinel/features/domain/entities/scan_report.dart';
import 'package:path_sentinel/features/domain/entities/signature.dart';
import 'package:path_sentinel/utils/exceptions.dart';
import 'package:path_sentinel/utils/result.dart';
import 'package:path_sentinel/utils/signature.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeFileSystem fs;
  late FakeLocalDb db;
  late ScanRepositoryImpl repo;

  const tree = 'locale|&|lua|&|plugins|&|skins';
  final signature = Signature(
    software: 'Logiciel test',
    severity: 'CRITICAL',
    cve: 'CVE-2099-00001',
    description: 'd',
    remediation: 'r',
    normalizedTree: tree,
    structureHash: structureHash(tree),
  );

  setUp(() {
    fs = FakeFileSystem();
    db = FakeLocalDb();
    repo = ScanRepositoryImpl(fileSystemService: fs, localDbService: db);
  });

  ScanReport ok(Result<ScanReport> r) {
    expect(r, isA<Success<ScanReport>>());
    return (r as Success<ScanReport>).value!;
  }

  test('signature connue : vulnérabilité détectée', () async {
    fs.names = ['Skins', 'plugins', 'LUA', 'locale'];
    db.knownSignature = signature;

    final r = ok(await repo.scan(path: 'C:\\VLC'));

    expect(r.isVulnerable, isTrue);
    expect(r.severity, 'CRITICAL');
    expect(r.cve, 'CVE-2099-00001');
    expect(r.normalizedTree, tree);
    expect(r.structureHash, signature.structureHash);
  });

  test('signature inconnue : aucune correspondance', () async {
    fs.names = ['bin', 'conf'];
    db.knownSignature = signature;

    final r = ok(await repo.scan(path: 'C:\\Autre'));

    expect(r.isVulnerable, isFalse);
    expect(r.software, isNull);
  });

  test('le scan est enregistré dans l\'historique', () async {
    fs.names = ['bin'];
    await repo.scan(path: 'C:\\Autre');
    expect(db.inserted, hasLength(1));
    expect(db.inserted.single.path, 'C:\\Autre');
  });

  test('dossier vide ou ignoré : erreur, rien d\'enregistré', () async {
    fs.names = ['Thumbs.db', '.git'];
    final r = await repo.scan(path: 'C:\\Vide');
    expect(r, isA<Error<ScanReport>>());
    expect(db.inserted, isEmpty);
  });

  test('dossier illisible : erreur avec la raison', () async {
    fs.error = ServerException(reason: 'Dossier introuvable');
    final r = await repo.scan(path: 'Z:\\nulle-part');
    expect(r, isA<Error<ScanReport>>());
    expect((r as Error).reason, 'Dossier introuvable');
  });

  test('un échec d\'écriture de l\'historique ne cache pas le verdict', () async {
    fs.names = ['locale', 'lua', 'plugins', 'skins'];
    db.knownSignature = signature;
    db.failInsertScan = true;

    final r = ok(await repo.scan(path: 'C:\\VLC'));
    expect(r.isVulnerable, isTrue);
  });
}
