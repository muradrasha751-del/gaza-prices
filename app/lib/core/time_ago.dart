/// "قبل 3 ساعات" style labels, plus how fresh a price is.
enum Freshness { fresh, aging, old }

Freshness freshnessOf(DateTime updatedAt, {DateTime? now}) {
  final age = (now ?? DateTime.now()).difference(updatedAt);
  if (age.inHours < 12) return Freshness.fresh;
  if (age.inHours < 48) return Freshness.aging;
  return Freshness.old;
}

/// Arabic counting: 1 ساعة, 2 ساعتين, 3–10 ساعات, 11+ ساعة.
String _count(int n, String one, String two, String few) {
  if (n == 1) return one;
  if (n == 2) return two;
  if (n <= 10) return '$n $few';
  return '$n $one';
}

String timeAgo(DateTime updatedAt, {DateTime? now}) {
  final age = (now ?? DateTime.now()).difference(updatedAt);
  if (age.inMinutes < 1) return 'هلّق';
  if (age.inMinutes < 60) return 'قبل ${_count(age.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق')}';
  if (age.inHours < 24) return 'قبل ${_count(age.inHours, 'ساعة', 'ساعتين', 'ساعات')}';
  if (age.inDays == 1) return 'مبارح';
  return 'قبل ${_count(age.inDays, 'يوم', 'يومين', 'أيام')}';
}
