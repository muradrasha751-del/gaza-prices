import '../../core/result.dart';
import '../../data/models/meta.dart';
import '../../data/repositories/prices_repository.dart';
import 'base_view_model.dart';

/// Lists of areas and items, and the user's chosen area. Lives for the whole app.
class AppViewModel extends BaseViewModel {
  final PricesRepository _repo;
  Meta? meta;
  String? areaId;

  AppViewModel(this._repo) {
    areaId = _repo.savedAreaId;
  }

  Area? get area => meta?.area(areaId);

  Future<void> load() async {
    setLoading();
    switch (await _repo.meta()) {
      case Ok(:final value):
        meta = value;
        setReady();
      case Err(:final failure):
        setError(failure);
    }
  }

  Future<void> chooseArea(String id) async {
    areaId = id;
    await _repo.saveArea(id);
    notify();
  }

  /// Finds an item from what the user typed ("سكر", "السكر", "زيت قلي").
  Item? matchItem(String query) {
    final q = query.trim().replaceAll('ال', '');
    if (q.isEmpty || meta == null) return null;
    for (final item in meta!.items) {
      final name = item.name.replaceAll('ال', '');
      if (name.contains(q) || q.contains(name)) return item;
    }
    return null;
  }
}
