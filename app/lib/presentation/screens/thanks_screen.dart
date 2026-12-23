import 'package:flutter/material.dart';

/// Step 6: done. The price is saved with the time, so neighbours see it.
class ThanksScreen extends StatelessWidget {
  final String shopName;
  const ThanksScreen({super.key, required this.shopName});

  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('شكراً')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          CircleAvatar(radius: 36, backgroundColor: const Color(0x1F1F7A5A), child: Icon(Icons.check, size: 40, color: green)),
          const SizedBox(height: 16),
          const Text('شكراً لمساعدتك', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('انحفظ السعر في $shopName مع وقت التحديث، وجيرانك رح يشوفوه هلّق.',
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            child: const Text('رجوع للرئيسية'),
          ),
        ]),
      ),
    );
  }
}
