import 'package:material_ui/material_ui.dart';
import 'package:path_sentinel/utils/result.dart';

class StateNotifier extends ChangeNotifier {
  bool _running = false;
  Result? _result;

  bool get running => _running;
  bool get completed => _result != null;
  bool get error => _result is Error;
  Result? get result => _result;

  void execute(FutureResult Function() cb) async {
    if (_running) return;
    _running = true;
    _result = null;
    notifyListeners();
    _result = await cb();
    _running = false;
    notifyListeners();
  }
}
