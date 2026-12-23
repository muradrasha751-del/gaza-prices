import 'package:flutter/material.dart';

import '../../core/time_ago.dart';

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final Color background;
  const Pill(this.text, {super.key, required this.color, required this.background});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
      );
}

/// Green when fresh, amber when a day old, red when older than two days.
class FreshnessPill extends StatelessWidget {
  final DateTime updatedAt;
  const FreshnessPill(this.updatedAt, {super.key});

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (freshnessOf(updatedAt)) {
      Freshness.fresh => (const Color(0xFF1F7A5A), const Color(0xFFE3F4EC)),
      Freshness.aging => (const Color(0xFF8A5A00), const Color(0xFFFFF1D6)),
      Freshness.old => (const Color(0xFFB3261E), const Color(0xFFFDE7E5)),
    };
    return Pill('آخر تحديث ${timeAgo(updatedAt)}', color: fg, background: bg);
  }
}

class SamplePill extends StatelessWidget {
  const SamplePill({super.key});
  @override
  Widget build(BuildContext context) =>
      const Pill('مثال', color: Colors.black54, background: Color(0xFFEDEDED));
}
