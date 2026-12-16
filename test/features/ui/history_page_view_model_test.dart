import 'package:flutter_test/flutter_test.dart';
import 'package:path_sentinel/features/ui/pages/history/history_page_view_model.dart';
import 'package:path_sentinel/utils/result.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeHistoryRepository repo;
  late HistoryPageViewModel vm;

  setUp(() {
    repo = FakeHistoryRepository()..scans = [report(id: 1), report(id: 2), report(id: 3)];
    vm = HistoryPageViewModel(repository: repo);
  });

  test('load remplit la liste', () async {
    vm.load();
    await settle(vm);
    expect(vm.reports.map((r) => r.id), [1, 2, 3]);
  });

  test('deleteScan supprime puis recharge', () async {
    vm.load();
    await settle(vm);
    vm.deleteScan(id: 2);
    await settle(vm);
    expect(vm.reports.map((r) => r.id), [1, 3]);
  });

  test('clear vide la liste', () async {
    vm.load();
    await settle(vm);
    vm.clear();
    await settle(vm);
    expect(vm.reports, isEmpty);
  });

  test('erreur de lecture : le résultat est une Error', () async {
    repo.fail = true;
    vm.load();
    await settle(vm);
    expect(vm.error, isTrue);
    expect((vm.result as Error).reason, 'lecture impossible');
  });
}
