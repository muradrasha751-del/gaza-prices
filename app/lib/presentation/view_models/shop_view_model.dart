import '../../core/result.dart';
import '../../data/models/price_entry.dart';
import '../../data/repositories/prices_repository.dart';
import 'base_view_model.dart';

class ShopViewModel extends BaseViewModel {
  final PricesRepository _repo;
  final String shopId;
  Shop? shop;

  ShopViewModel(this._repo, this.shopId);

  Future<void> load() async {
    setLoading();
    switch (await _repo.shop(shopId)) {
      case Ok(:final value):
        shop = value;
        setReady();
      case Err(:final failure):
        setError(failure);
    }
  }
}
