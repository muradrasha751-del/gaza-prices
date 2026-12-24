import 'package:flutter/material.dart';

import '../../core/di.dart';
import '../../data/models/meta.dart';
import '../view_models/app_view_model.dart';
import '../view_models/base_view_model.dart';
import '../view_models/search_view_model.dart';
import '../widgets/price_card.dart';
import '../widgets/state_views.dart';
import 'shop_screen.dart';
import 'update_price_screen.dart';

/// Step 3 (target moment): nearby shops, cheapest first, with how fresh each price is.
class ResultsScreen extends StatefulWidget {
  final Item item;
  const ResultsScreen({super.key, required this.item});
  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late final app = sl<AppViewModel>();
  late final vm = SearchViewModel(sl(), areaId: app.areaId!, itemId: widget.item.id);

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.item.name} – ${widget.item.unit}')),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          if (vm.isLoading || vm.state == ViewState.idle) return const LoadingView();
          if (vm.failure != null) return ErrorView(failure: vm.failure!, onRetry: vm.load);
          if (vm.results.isEmpty) return const EmptyView('ما في أسعار لهاي المادة بمنطقتك لسا.');
          final best = vm.bestShopId;
          return RefreshIndicator(
            onRefresh: vm.load,
            child: ListView(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text('${vm.results.length} محلات قريبة منك في ${app.area?.name ?? ''} – مرتبة من الأرخص',
                    style: const TextStyle(color: Colors.black54, fontSize: 13)),
              ),
              for (final r in vm.results)
                PriceCard(
                  title: r.shopName,
                  entry: r.entry,
                  best: r.shopId == best,
                  onTap: () async {
                    await Navigator.push(context,
                        MaterialPageRoute(builder: (_) => ShopScreen(shopId: r.shopId, focusItemId: widget.item.id)));
                    vm.load(); // the price may have been updated
                  },
                  onUpdate: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UpdatePriceScreen(
                          shopId: r.shopId,
                          shopName: r.shopName,
                          initialItemId: widget.item.id,
                        ),
                      ),
                    );
                    vm.load();
                  },
                ),
              const SizedBox(height: 24),
            ]),
          );
        },
      ),
    );
  }
}
