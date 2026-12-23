import 'package:flutter/material.dart';

import '../../core/di.dart';
import '../view_models/app_view_model.dart';
import '../view_models/base_view_model.dart';
import '../view_models/shop_view_model.dart';
import '../widgets/price_card.dart';
import '../widgets/state_views.dart';
import 'update_price_screen.dart';

/// Step 4: one shop and all its prices. From here the shopper updates a price.
class ShopScreen extends StatefulWidget {
  final String shopId;
  final String? focusItemId;
  const ShopScreen({super.key, required this.shopId, this.focusItemId});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final app = sl<AppViewModel>();
  late final vm = ShopViewModel(sl(), widget.shopId);

  @override
  void initState() {
    super.initState();
    vm.load();
  }

  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UpdatePriceScreen(
          shopId: widget.shopId,
          shopName: vm.shop?.name ?? '',
          initialItemId: widget.focusItemId,
        ),
      ),
    );
    vm.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final shop = vm.shop;
        return Scaffold(
          appBar: AppBar(title: Text(shop?.name ?? 'المحل')),
          bottomNavigationBar: shop == null
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton.icon(
                      onPressed: _update,
                      icon: const Icon(Icons.edit_note),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                      label: const Text('اشتريت من هون؟ أكّد أو حدّث السعر'),
                    ),
                  ),
                ),
          body: () {
            if (shop == null && (vm.isLoading || vm.state == ViewState.idle)) return const LoadingView();
            if (shop == null && vm.failure != null) return ErrorView(failure: vm.failure!, onRetry: vm.load);
            final prices = [...shop!.prices]
              ..sort((a, b) => a.itemId == widget.focusItemId ? -1 : (b.itemId == widget.focusItemId ? 1 : 0));
            return ListView(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text('كل الأسعار في المحل – ${app.meta?.area(shop.area)?.name ?? ''}',
                    style: const TextStyle(color: Colors.black54)),
              ),
              for (final p in prices)
                PriceCard(
                  title: app.meta?.item(p.itemId)?.name ?? p.itemId,
                  subtitle: app.meta?.item(p.itemId)?.unit,
                  entry: p,
                ),
              const SizedBox(height: 16),
            ]);
          }(),
        );
      },
    );
  }
}
