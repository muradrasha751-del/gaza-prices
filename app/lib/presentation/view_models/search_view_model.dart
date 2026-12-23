import '../../core/result.dart';
import '../../core/time_ago.dart';
import '../../data/models/price_entry.dart';
import '../../data/repositories/prices_repository.dart';
import 'base_view_model.dart';

class SearchViewModel extends BaseViewModel {
  final PricesRepository _repo;
  final String areaId;
  final String itemId;
  List<ShopPrice> results = const [];

  SearchViewModel(this._repo, {required this.areaId, required this.itemId});

  Future<void> load() async {
    setLoading();
    switch (await _repo.search(areaId, itemId)) {
      case Ok(:final value):
        results = value;
        setReady();
      case Err(:final failure):
        setError(failure);
    }
  }

  /// The shop we recommend: cheapest in-stock price that is not old and not suspicious.
  String? get bestShopId {
    final ok = results
        .where((r) =>
            r.entry.inStock &&
            !r.entry.suspicious &&
            r.entry.price != null &&
            freshnessOf(r.entry.updatedAt) != Freshness.old)
        .toList()
      ..sort((a, b) => a.entry.price!.compareTo(b.entry.price!));
    return ok.isEmpty ? null : ok.first.shopId;
  }
}
