import 'package:path_sentinel/features/domain/entities/scan_report.dart';
import 'package:path_sentinel/features/domain/repositories/scan_repository.dart';
import 'package:path_sentinel/utils/result.dart';

/// Données fictives : le vrai scan remplacera cette classe.
class ScanRepositoryImpl implements ScanRepository {
  @override
  FutureResult<ScanReport> scan({String path = ""}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final lower = path.toLowerCase();
    final vlc = lower.contains('vlc');
    final ssl = lower.contains('openssl');

    return Success(value: ScanReport(
      path: path,
      date: DateTime.now(),
      software: vlc ? 'VLC Media Player 3.0.18' : ssl ? 'OpenSSL 3.0.7' : null,
      severity: vlc ? 'CRITICAL' : ssl ? 'HIGH' : null,
      cve: vlc || ssl ? 'CVE (exemple)' : null,
      description: vlc || ssl ? 'Description fictive de la vulnérabilité.' : null,
      remediation: vlc || ssl ? 'Mettre à jour vers une version corrigée.' : null,
    ));
  }
}