import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaza_prices/data/models/price_entry.dart';
import 'package:gaza_prices/presentation/widgets/price_card.dart';

void main() {
  testWidgets('result card shows a visible update button (user test 1)', (tester) async {
    var tapped = false;
    final entry = PriceEntry(
      itemId: 'sugar',
      price: 7,
      inStock: true,
      updatedAt: DateTime.now(),
      confirmations: 1,
      sample: false,
    );
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: PriceCard(title: 'بقالة', entry: entry, onUpdate: () => tapped = true)),
      ),
    ));
    expect(find.text('اشتريت من هون؟ حدّث السعر'), findsOneWidget);
    await tester.tap(find.text('اشتريت من هون؟ حدّث السعر'));
    expect(tapped, isTrue);
  });

  testWidgets('shop page cards have no update button', (tester) async {
    final entry = PriceEntry(
      itemId: 'rice', price: 9, inStock: true, updatedAt: DateTime.now(), confirmations: 0, sample: true);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: PriceCard(title: 'رز', entry: entry))));
    expect(find.text('اشتريت من هون؟ حدّث السعر'), findsNothing);
  });
}
