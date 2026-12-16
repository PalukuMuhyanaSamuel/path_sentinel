import 'package:flutter_test/flutter_test.dart';
import 'package:path_sentinel/features/data/repositories/signature_repository_impl.dart';
import 'package:path_sentinel/features/domain/entities/signature.dart';
import 'package:path_sentinel/features/domain/entities/sync_report.dart';
import 'package:path_sentinel/utils/exceptions.dart';
import 'package:path_sentinel/utils/result.dart';
import 'package:path_sentinel/utils/signature.dart';

import '../../helpers/fakes.dart';

Signature sig(String tree, {String? hash}) => Signature(
      software: 'Logiciel',
      severity: 'HIGH',
      cve: 'CVE-2099-00001',
      description: 'd',
      remediation: 'r',
      normalizedTree: tree,
      structureHash: hash ?? structureHash(tree),
    );

void main() {
  late FakeRemote remote;
  late FakeLocalDb db;
  late SignatureRepositoryImpl repo;

  setUp(() {
    remote = FakeRemote();
    db = FakeLocalDb();
    repo = SignatureRepositoryImpl(remoteDbService: remote, localDbService: db);
  });

  test('succès : remplace la base locale et note la date', () async {
    remote.signatures = [sig('a|&|b'), sig('c|&|d')];

    final r = await repo.sync();

    expect(r, isA<Success<SyncReport>>());
    expect((r as Success<SyncReport>).value, const SyncReport(imported: 2, skipped: 0));
    expect(db.replaced, hasLength(2));
    expect(DateTime.tryParse(db.settings['last_sync'] ?? ''), isNotNull);
  });

  test('ignore les signatures dont le hash ne correspond pas', () async {
    remote.signatures = [sig('a|&|b'), sig('c|&|d', hash: 'faux')];

    final r = await repo.sync();

    expect((r as Success<SyncReport>).value, const SyncReport(imported: 1, skipped: 1));
    expect(db.replaced, hasLength(1));
  });

  test('liste vide : refuse de vider la base locale', () async {
    remote.signatures = [];

    final r = await repo.sync();

    expect(r, isA<Error<SyncReport>>());
    expect(db.replaced, isNull);
    expect(db.settings.containsKey('last_sync'), isFalse);
  });

  test('serveur injoignable : erreur, base locale intacte', () async {
    remote.error = ServerException(reason: 'Serveur injoignable');

    final r = await repo.sync();

    expect((r as Error).reason, 'Serveur injoignable');
    expect(db.replaced, isNull);
  });
}
