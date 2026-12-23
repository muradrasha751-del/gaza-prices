import '../../core/failures.dart';
import '../../core/result.dart';
import '../../data/models/parsed_price.dart';
import '../../data/repositories/prices_repository.dart';
import 'base_view_model.dart';

enum UpdateStep { write, review, saved }

/// The AI step: free text -> AI suggestion -> user confirms or corrects -> save.
class UpdatePriceViewModel extends BaseViewModel {
  final PricesRepository _repo;
  final String shopId;

  UpdateStep step = UpdateStep.write;
  ParsedPrice? suggestion; // what the AI said (null when entered by hand)

  // The values the user is about to save (start from the AI suggestion).
  String? itemId;
  double? price;
  bool inStock = true;

  UpdatePriceViewModel(this._repo, {required this.shopId, String? initialItemId}) {
    itemId = initialItemId;
  }

  Future<void> understand(String text) async {
    if (text.trim().isEmpty) {
      setError(const ServerFailure('bad_text', 'اكتب جملة قصيرة فيها المادة والسعر.'));
      return;
    }
    setLoading();
    switch (await _repo.parse(text.trim())) {
      case Ok(:final value):
        suggestion = value;
        itemId = value.itemId ?? itemId;
        price = value.price;
        inStock = value.inStock;
        step = UpdateStep.review;
        setReady();
      case Err(:final failure):
        setError(failure);
    }
  }

  /// Skip the AI and fill the form by hand.
  void enterManually() {
    suggestion = null;
    step = UpdateStep.review;
    failure = null;
    setReady();
  }

  void setItem(String? id) {
    itemId = id;
    notify();
  }

  void setPrice(String text) {
    price = double.tryParse(text.replaceAll(',', '.').trim());
    notify();
  }

  void setInStock(bool v) {
    inStock = v;
    notify();
  }

  bool get canSave => itemId != null && (!inStock || (price != null && price! > 0));

  SaveSource get source {
    final s = suggestion;
    if (s == null) return SaveSource.manual;
    final same = s.itemId == itemId && s.price == price && s.inStock == inStock;
    return same ? SaveSource.aiConfirmed : SaveSource.aiCorrected;
  }

  Future<void> save() async {
    if (!canSave) return;
    setLoading();
    switch (await _repo.savePrice(
      shopId: shopId,
      itemId: itemId!,
      price: inStock ? price : null,
      inStock: inStock,
      source: source,
    )) {
      case Ok():
        step = UpdateStep.saved;
        setReady();
      case Err(:final failure):
        setError(failure);
    }
  }
}
