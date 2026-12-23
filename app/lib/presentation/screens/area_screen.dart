import 'package:flutter/material.dart';

import '../../core/di.dart';
import '../view_models/app_view_model.dart';
import '../widgets/state_views.dart';
import 'home_screen.dart';

/// Step 1: "وين ساكن؟" – pick the area once, it is remembered.
class AreaScreen extends StatefulWidget {
  final bool changing;
  const AreaScreen({super.key, this.changing = false});

  @override
  State<AreaScreen> createState() => _AreaScreenState();
}

class _AreaScreenState extends State<AreaScreen> {
  final app = sl<AppViewModel>();
  String? selected;

  @override
  void initState() {
    super.initState();
    selected = app.areaId;
    if (app.meta == null) app.load();
  }

  Future<void> _continue() async {
    await app.chooseArea(selected!);
    if (!mounted) return;
    if (widget.changing) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.changing ? 'غيّر المنطقة' : 'أهلاً بك')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          if (app.meta == null) {
            return app.failure != null ? ErrorView(failure: app.failure!, onRetry: app.load) : const LoadingView();
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('وين ساكن؟', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('عشان نوريك أسعار المحلات القريبة منك', style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 3,
                  children: [
                    for (final a in app.meta!.areas)
                      ChoiceChip(
                        label: SizedBox(width: double.infinity, child: Text(a.name, textAlign: TextAlign.center)),
                        selected: selected == a.id,
                        onSelected: (_) => setState(() => selected = a.id),
                      ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: selected == null ? null : _continue,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: const Text('متابعة'),
              ),
            ]),
          );
        },
      ),
    );
  }
}
