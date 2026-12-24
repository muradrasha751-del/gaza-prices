import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gaza_prices/core/api_client.dart';
import 'package:gaza_prices/core/failures.dart';
import 'package:gaza_prices/core/result.dart';
import 'package:gaza_prices/core/time_ago.dart';
import 'package:gaza_prices/data/repositories/prices_repository.dart';
import 'package:gaza_prices/presentation/view_models/search_view_model.dart';
import 'package:gaza_prices/presentation/view_models/update_price_view_model.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PricesRepository> repoWith(Future<http.Response> Function(http.Request) handler) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return PricesRepository(ApiClient(MockClient(handler), baseUrl: 'http://test'), prefs);
}

http.Response jsonRes(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

void main() {
  group('freshness', () {
    final now = DateTime(2026, 12, 23, 12);
    test('labels', () {
      expect(timeAgo(now.subtract(const Duration(minutes: 5)), now: now), 'قبل 5 دقائق');
      expect(timeAgo(now.subtract(const Duration(hours: 11)), now: now), 'قبل 11 ساعة');
      expect(timeAgo(now.subtract(const Duration(days: 2)), now: now), 'قبل يومين');
      expect(timeAgo(now.subtract(const Duration(hours: 1)), now: now), 'قبل ساعة');
      expect(timeAgo(now.subtract(const Duration(days: 1, hours: 2)), now: now), 'مبارح');
    });
    test('levels', () {
      expect(freshnessOf(now.subtract(const Duration(hours: 2)), now: now), Freshness.fresh);
      expect(freshnessOf(now.subtract(const Duration(hours: 30)), now: now), Freshness.aging);
      expect(freshnessOf(now.subtract(const Duration(days: 3)), now: now), Freshness.old);
    });
  });

  group('AI update flow', () {
    test('accepting the AI suggestion as-is is saved as ai_confirmed', () async {
      String? savedSource;
      final repo = await repoWith((req) async {
        if (req.url.path.endsWith('/parse')) {
          return jsonRes({'parsed': {'itemId': 'sugar', 'price': 7, 'inStock': true}, 'issues': []});
        }
        savedSource = jsonDecode(req.body)['source'] as String;
        return jsonRes({'ok': true, 'shop': {'id': 'nus-1', 'name': 'x', 'area': 'nuseirat', 'prices': []}});
      });
      final vm = UpdatePriceViewModel(repo, shopId: 'nus-1');
      await vm.understand('السكر ب 7');
      expect(vm.step, UpdateStep.review);
      expect(vm.itemId, 'sugar');
      expect(vm.price, 7);
      await vm.save();
      expect(vm.step, UpdateStep.saved);
      expect(savedSource, 'ai_confirmed');
    });

    test('correcting the price is saved as ai_corrected', () async {
      String? savedSource;
      final repo = await repoWith((req) async {
        if (req.url.path.endsWith('/parse')) {
          return jsonRes({'parsed': {'itemId': 'rice', 'price': 9, 'inStock': true}, 'issues': []});
        }
        savedSource = jsonDecode(req.body)['source'] as String;
        return jsonRes({'ok': true, 'shop': {'id': 'nus-1', 'name': 'x', 'area': 'nuseirat', 'prices': []}});
      });
      final vm = UpdatePriceViewModel(repo, shopId: 'nus-1');
      await vm.understand('رز 9');
      vm.setPrice('8.5');
      await vm.save();
      expect(savedSource, 'ai_corrected');
    });

    test('AI limit error is shown in Arabic and the user can type by hand', () async {
      final repo = await repoWith((req) async => jsonRes({'error': 'ai_limit_user'}, 429));
      final vm = UpdatePriceViewModel(repo, shopId: 'nus-1');
      await vm.understand('سكر 7');
      expect(vm.failure, isA<ServerFailure>());
      expect(vm.failure!.message, contains('بإيدك'));
      vm.enterManually();
      expect(vm.step, UpdateStep.review);
      expect(vm.canSave, isFalse);
      vm.setItem('sugar');
      vm.setPrice('7');
      expect(vm.canSave, isTrue);
    });
  });

  test('a suspicious price is never recommended as the cheapest', () async {
    final now = DateTime.now().toIso8601String();
    final repo = await repoWith((req) async => jsonRes({
          'results': [
            {'shopId': 'a', 'shopName': 'A', 'itemId': 'sugar', 'price': 6.5, 'inStock': true, 'updatedAt': now},
            {'shopId': 'b', 'shopName': 'B', 'itemId': 'sugar', 'price': 7, 'inStock': true, 'updatedAt': now},
            {'shopId': 'fake', 'shopName': 'F', 'itemId': 'sugar', 'price': 2, 'inStock': true, 'updatedAt': now, 'suspicious': true},
          ]
        }));
    final vm = SearchViewModel(repo, areaId: 'nuseirat', itemId: 'sugar');
    await vm.load();
    expect(vm.results.last.entry.suspicious, isTrue);
    expect(vm.bestShopId, 'a');
  });

  test('search results keep server order', () async {
    final repo = await repoWith((req) async => jsonRes({
          'results': [
            {'shopId': 'a', 'shopName': 'A', 'itemId': 'sugar', 'price': 6, 'inStock': true, 'updatedAt': DateTime.now().toIso8601String()},
            {'shopId': 'b', 'shopName': 'B', 'itemId': 'sugar', 'price': 7, 'inStock': true, 'updatedAt': DateTime.now().toIso8601String()},
          ]
        }));
    final r = await repo.search('nuseirat', 'sugar');
    expect(r, isA<Ok>());
    expect((r as Ok).value.first.shopId, 'a');
  });
}
