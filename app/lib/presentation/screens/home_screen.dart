import 'package:flutter/material.dart';

import '../../core/di.dart';
import '../../data/models/meta.dart';
import '../view_models/app_view_model.dart';
import '../widgets/state_views.dart';
import 'area_screen.dart';
import 'results_screen.dart';

/// Step 2: search for an item or tap one of the common items.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final app = sl<AppViewModel>();
  final _search = TextEditingController();
  String? _notFound;

  @override
  void initState() {
    super.initState();
    if (app.meta == null) app.load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Item item) {
    setState(() => _notFound = null);
    Navigator.push(context, MaterialPageRoute(builder: (_) => ResultsScreen(item: item)));
  }

  void _submit(String q) {
    final item = app.matchItem(q);
    if (item != null) {
      _open(item);
    } else {
      setState(() => _notFound = 'ما لقينا "$q". جرّب وحدة من المواد تحت.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('أسعار غزة'),
          actions: [
            TextButton.icon(
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const AreaScreen(changing: true))),
              icon: const Icon(Icons.place_outlined, color: Colors.white, size: 18),
              label: Text(app.area?.name ?? 'المنطقة', style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        body: app.meta == null
            ? (app.failure != null ? ErrorView(failure: app.failure!, onRetry: app.load) : const LoadingView())
            : ListView(padding: const EdgeInsets.all(16), children: [
                TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _submit,
                  decoration: InputDecoration(
                    hintText: 'شو بدك تشتري؟ مثلاً: سكر',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                if (_notFound != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_notFound!, style: const TextStyle(color: Color(0xFFB3261E))),
                  ),
                const SizedBox(height: 20),
                const Text('المواد الأساسية', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final item in app.meta!.items)
                    ActionChip(label: Text(item.name), onPressed: () => _open(item)),
                ]),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'الأسعار بيحدّثها الناس اللي بيشتروا. الأسعار المكتوب عليها "مثال" لسا ما حدّثها حدا.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ]),
      ),
    );
  }
}
