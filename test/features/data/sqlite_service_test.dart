import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_sentinel/features/data/services/sqlite/sqlite_service.dart';
import 'package:path_sentinel/features/domain/entities/signature.dart';
import 'package:path_sentinel/utils/signature.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/fakes.dart';

Signature sig(String tree) => Signature(
      software: 'Software',
      severity: 'HIGH',
      cve: 'CVE-2099-00001',
      description: 'd',
      remediation: 'r',
      normalizedTree: tree,
      structureHash: structureHash(tree),
    );

void main() {
  late Directory dir;
  late SqliteService db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    dir = Directory.systemTemp.createTempSync('ps_db_');
    db = SqliteService(path: '${dir.path}${Platform.pathSeparator}test.db');
  });

  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  test('première ouverture : la signature de démonstration est présente', () async {
    expect(await db.countSignatures(), 1);
    final demo = await db.findSignatureByHash(hash: structureHash('locale|&|lua|&|plugins|&|skins'));
    expect(demo?.severity, 'CRITICAL');
  });

  test('replaceSignatures remplace tout, y compris la démonstration', () async {
    await db.replaceSignatures(signatures: [sig('a|&|b'), sig('c|&|d')]);

    expect(await db.countSignatures(), 2);
    expect(await db.findSignatureByHash(hash: structureHash('a|&|b')), isNotNull);
    expect(await db.findSignatureByHash(hash: structureHash('locale|&|lua|&|plugins|&|skins')), isNull);
  });

  test('deux signatures au même hash : une seule est gardée', () async {
    await db.replaceSignatures(signatures: [sig('a|&|b'), sig('a|&|b')]);
    expect(await db.countSignatures(), 1);
  });

  test('hash inconnu : null', () async {
    expect(await db.findSignatureByHash(hash: 'inconnu'), isNull);
  });

  test('historique : insertion, ordre du plus récent au plus ancien', () async {
    await db.insertScan(report: report(path: 'old').copyDate(DateTime(2026, 1, 1)));
    await db.insertScan(report: report(path: 'new').copyDate(DateTime(2026, 6, 1)));

    final scans = await db.readScans();

    expect(scans.map((s) => s.path), ['new', 'old']);
  });

  test('historique : suppression d\'une ligne puis effacement complet', () async {
    await db.insertScan(report: report(path: 'a'));
    await db.insertScan(report: report(path: 'b'));

    final first = (await db.readScans()).first;
    await db.deleteScan(id: first.id);
    expect(await db.readScans(), hasLength(1));

    await db.clearScans();
    expect(await db.readScans(), isEmpty);
  });

  test('réglages : valeur absente, écriture, écrasement', () async {
    expect(await db.readSetting(key: 'theme_mode'), isNull);
    await db.writeSetting(key: 'theme_mode', value: 'dark');
    await db.writeSetting(key: 'theme_mode', value: 'light');
    expect(await db.readSetting(key: 'theme_mode'), 'light');
  });

  test('databasePath renvoie le fichier utilisé', () async {
    expect(await db.databasePath(), endsWith('test.db'));
  });
}
