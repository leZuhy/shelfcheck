/// Pomoćne funkcije za prikaz datuma i rokova na bosanskom.

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}.';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Broj dana od danas do [d] (negativno ako je prošlo).
int daysUntil(DateTime d) =>
    _day(d).difference(_day(DateTime.now())).inDays;

/// "danas", "sutra", "za 3 dana", "prije 2 dana"...
String relativeDays(DateTime d) {
  final n = daysUntil(d);
  if (n == 0) return 'danas';
  if (n == 1) return 'sutra';
  if (n == -1) return 'jučer';
  if (n > 0) return 'za $n ${dayWord(n)}';
  return 'prije ${-n} ${dayWord(-n)}';
}

/// Ispravan oblik riječi "dan" uz broj (1 dan, 2 dana, 5 dana, 21 dan).
String dayWord(int n) {
  final lastTwo = n % 100;
  final last = n % 10;
  if (last == 1 && lastTwo != 11) return 'dan';
  return 'dana';
}

String timeAgo(DateTime t) {
  final diff = DateTime.now().difference(t);
  if (diff.inMinutes < 1) return 'upravo';
  if (diff.inMinutes < 60) return 'prije ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'prije ${diff.inHours} h';
  return 'prije ${diff.inDays} ${dayWord(diff.inDays)}';
}

/// 1 knjiga, 2 knjige, 5 knjiga.
String bookWord(int n) {
  final lastTwo = n % 100;
  final last = n % 10;
  if (last == 1 && lastTwo != 11) return 'knjiga';
  if (last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14)) return 'knjige';
  return 'knjiga';
}
