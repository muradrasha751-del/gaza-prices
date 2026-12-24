import 'package:flutter/material.dart';

import '../../data/models/price_entry.dart';
import 'badges.dart';

String formatPrice(double? p) {
  if (p == null) return '—';
  return p == p.roundToDouble() ? '${p.toInt()} ₪' : '${p.toStringAsFixed(1)} ₪';
}

class PriceCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final PriceEntry entry;
  final bool best;
  final VoidCallback? onTap;

  const PriceCard({
    super.key,
    required this.title,
    required this.entry,
    this.subtitle,
    this.best = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: best ? green : const Color(0xFFE3E3E3), width: best ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ],
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  if (best) Pill('الأرخص المتوفر', color: Colors.white, background: green),
                  FreshnessPill(entry.updatedAt),
                  if (!entry.inStock)
                    const Pill('مش متوفر', color: Color(0xFFB3261E), background: Color(0xFFFDE7E5)),
                  if (entry.suspicious)
                    const Pill('غير مؤكد', color: Color(0xFF8A5A00), background: Color(0xFFFFF1D6)),
                  if (entry.sample) const SamplePill(),
                ]),
                if (!entry.sample) ...[
                  const SizedBox(height: 4),
                  Text(
                    entry.suspicious
                        ? 'أرخص بكتير من باقي المحلات – بلّغ عنه شخص واحد، تأكد قبل ما تروح'
                        : entry.confirmations > 1
                            ? '${entry.confirmations} أشخاص أكدوا السعر'
                            : 'بلّغ عنه شخص واحد',
                    style: TextStyle(
                      fontSize: 11,
                      color: entry.suspicious ? const Color(0xFF8A5A00) : Colors.black54,
                    ),
                  ),
                ],
              ]),
            ),
            const SizedBox(width: 12),
            Text(formatPrice(entry.price),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: entry.inStock ? green : Colors.black38,
                )),
          ]),
        ),
      ),
    );
  }
}
