import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api_client.dart';
import '../../core/result.dart';
import '../models/meta.dart';
import '../models/parsed_price.dart';
import '../models/price_entry.dart';

/// Where the save came from, kept so we can measure how often the AI was right.
enum SaveSource { manual, aiConfirmed, aiCorrected }

class PricesRepository {
  final ApiClient _api;
  final SharedPreferences _prefs;
  Meta? _meta;

  PricesRepository(this._api, this._prefs);

  static const _areaKey = 'area_id';

  String? get savedAreaId => _prefs.getString(_areaKey);
  Future<void> saveArea(String id) => _prefs.setString(_areaKey, id);

  Future<Result<Meta>> meta() async {
    if (_meta != null) return Ok(_meta!);
    final r = await _api.get('/meta');
    return switch (r) {
      Ok(:final value) => Ok(_meta = Meta.fromJson(value)),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<List<ShopPrice>>> search(String areaId, String itemId) async {
    final r = await _api.get('/search', {'area': areaId, 'item': itemId});
    return switch (r) {
      Ok(:final value) => Ok((value['results'] as List)
          .map((e) => ShopPrice.fromJson(e as Map<String, dynamic>))
          .toList()),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<Shop>> shop(String id) async {
    final r = await _api.get('/shops/$id');
    return switch (r) {
      Ok(:final value) => Ok(Shop.fromJson(value)),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<ParsedPrice>> parse(String text) async {
    final r = await _api.post('/parse', {'text': text});
    return switch (r) {
      Ok(:final value) => Ok(ParsedPrice.fromJson(value)),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<Shop>> savePrice({
    required String shopId,
    required String itemId,
    required double? price,
    required bool inStock,
    required SaveSource source,
  }) async {
    final r = await _api.post('/prices', {
      'shopId': shopId,
      'itemId': itemId,
      'price': price,
      'inStock': inStock,
      'source': switch (source) {
        SaveSource.manual => 'manual',
        SaveSource.aiConfirmed => 'ai_confirmed',
        SaveSource.aiCorrected => 'ai_corrected',
      },
    });
    return switch (r) {
      Ok(:final value) => Ok(Shop.fromJson(value['shop'] as Map<String, dynamic>)),
      Err(:final failure) => Err(failure),
    };
  }
}
