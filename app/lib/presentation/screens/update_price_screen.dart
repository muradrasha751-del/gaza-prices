import 'package:flutter/material.dart';

import '../../core/di.dart';
import '../view_models/app_view_model.dart';
import '../view_models/update_price_view_model.dart';
import '../widgets/price_card.dart';
import 'thanks_screen.dart';

/// Step 5 (the AI step): write what you saw in your own words, the AI fills the
/// form, you check it and save. Nothing is saved without the user's tap.
class UpdatePriceScreen extends StatefulWidget {
  final String shopId;
  final String shopName;
  final String? initialItemId;
  const UpdatePriceScreen({super.key, required this.shopId, required this.shopName, this.initialItemId});

  @override
  State<UpdatePriceScreen> createState() => _UpdatePriceScreenState();
}

class _UpdatePriceScreenState extends State<UpdatePriceScreen> {
  final app = sl<AppViewModel>();
  late final vm = UpdatePriceViewModel(sl(), shopId: widget.shopId, initialItemId: widget.initialItemId);
  final _text = TextEditingController();
  final _price = TextEditingController();

  @override
  void initState() {
    super.initState();
    vm.addListener(_onChange);
  }

  void _onChange() {
    if (vm.step == UpdateStep.saved && mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ThanksScreen(shopName: widget.shopName)));
    }
  }

  @override
  void dispose() {
    vm.removeListener(_onChange);
    vm.dispose();
    _text.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _understand() async {
    FocusScope.of(context).unfocus();
    await vm.understand(_text.text);
    if (vm.step == UpdateStep.review) _price.text = vm.price == null ? '' : formatPrice(vm.price).replaceAll(' ₪', '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تحديث سعر – ${widget.shopName}')),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: vm.step == UpdateStep.write ? _writeStep() : _reviewStep(),
        ),
      ),
    );
  }

  List<Widget> _writeStep() => [
        const Text('شو شفت بالمحل؟', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('اكتبها زي ما بتحكيها، والذكاء الاصطناعي برتبها إلك.', style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 12),
        TextField(
          controller: _text,
          maxLength: 200,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'مثلاً: السكر صار ب 7 شيكل',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const Text('لا تكتب اسمك أو رقمك. الجملة بتنبعت لخدمة ذكاء اصطناعي (Google Gemini) عشان تنفهم.',
            style: TextStyle(fontSize: 11, color: Colors.black54)),
        if (vm.failure != null) ...[
          const SizedBox(height: 8),
          Text(vm.failure!.message, style: const TextStyle(color: Color(0xFFB3261E))),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: vm.isLoading ? null : _understand,
          icon: vm.isLoading
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.auto_awesome),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          label: Text(vm.isLoading ? 'عم نفهم الرسالة…' : 'افهم الرسالة'),
        ),
        TextButton(onPressed: vm.isLoading ? null : vm.enterManually, child: const Text('بدي أدخل السعر بإيدي')),
      ];

  List<Widget> _reviewStep() {
    final s = vm.suggestion;
    final items = app.meta?.items ?? const [];
    return [
      if (s != null)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Icon(Icons.auto_awesome, color: Color(0xFF1D4ED8), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                s.isComplete
                    ? 'اقتراح من الذكاء الاصطناعي. راجعه وصلّحه إذا في غلط قبل الحفظ.'
                    : 'الذكاء الاصطناعي ما فهم كل إشي. كمّل الناقص بإيدك.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ]),
        ),
      const SizedBox(height: 16),
      DropdownButtonFormField<String>(
        value: items.any((i) => i.id == vm.itemId) ? vm.itemId : null,
        decoration: const InputDecoration(labelText: 'المادة', border: OutlineInputBorder()),
        items: [for (final i in items) DropdownMenuItem(value: i.id, child: Text('${i.name} (${i.unit})'))],
        onChanged: vm.setItem,
      ),
      const SizedBox(height: 12),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('متوفر بالمحل'),
        value: vm.inStock,
        onChanged: vm.setInStock,
      ),
      if (vm.inStock)
        TextField(
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: vm.setPrice,
          decoration: const InputDecoration(labelText: 'السعر بالشيكل', suffixText: '₪', border: OutlineInputBorder()),
        ),
      if (vm.failure != null) ...[
        const SizedBox(height: 8),
        Text(vm.failure!.message, style: const TextStyle(color: Color(0xFFB3261E))),
      ],
      const SizedBox(height: 20),
      FilledButton(
        onPressed: vm.canSave && !vm.isLoading ? vm.save : null,
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
        child: Text(vm.isLoading ? 'عم نحفظ…' : 'تأكيد وحفظ'),
      ),
    ];
  }
}
