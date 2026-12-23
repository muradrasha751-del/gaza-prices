import 'package:flutter/foundation.dart';

import '../../core/failures.dart';

enum ViewState { idle, loading, ready, error }

/// Shared loading/error handling. Never notifies after dispose.
abstract class BaseViewModel extends ChangeNotifier {
  ViewState state = ViewState.idle;
  Failure? failure;
  bool _disposed = false;

  bool get isLoading => state == ViewState.loading;

  void setLoading() {
    state = ViewState.loading;
    failure = null;
    notify();
  }

  void setReady() {
    state = ViewState.ready;
    notify();
  }

  void setError(Failure f) {
    failure = f;
    state = ViewState.error;
    notify();
  }

  void notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
