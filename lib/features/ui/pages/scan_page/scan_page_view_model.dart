import 'package:path_sentinel/features/domain/repositories/scan_repository.dart';
import 'package:path_sentinel/utils/state_notifier.dart';

class ScanPageViewModel extends StateNotifier {
  final ScanRepository repository;

  ScanPageViewModel({required this.repository});

  void scan({required String path}) {
    execute(() async {
      return await repository.scan(path: path);
    });
  }
}
