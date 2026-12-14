import 'package:path_sentinel/features/domain/entities/scan_report.dart';
import 'package:path_sentinel/utils/result.dart';

abstract class ScanRepository {
  FutureResult<ScanReport> scan({String path});
}
