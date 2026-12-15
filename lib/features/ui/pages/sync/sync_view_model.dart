import 'package:path_sentinel/features/domain/repositories/signature_repository.dart';
import 'package:path_sentinel/utils/state_notifier.dart';

class SyncViewModel extends StateNotifier {
  final SignatureRepository repository;

  /// Synchronisation automatique : pas de message en cas de succès.
  bool silent = false;

  SyncViewModel({required this.repository});

  void sync({bool silent = false}) {
    if (running) return;
    this.silent = silent;
    execute(() async => repository.sync());
  }
}