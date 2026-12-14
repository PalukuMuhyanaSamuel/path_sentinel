import 'package:get_it/get_it.dart';
import 'package:path_sentinel/features/data/repositories/scan_repository_impl.dart';
import 'package:path_sentinel/features/domain/repositories/scan_repository.dart';
import 'package:path_sentinel/features/ui/pages/scan_page/scan_page_view_model.dart';

final sl = GetIt.instance;

void setupServiceLocator() {
  sl.registerLazySingleton<ScanRepository>(() => ScanRepositoryImpl());
  sl.registerLazySingleton(() => ScanPageViewModel(repository: sl()));
}