import '../model/trail_model.dart';

/// US16: search trails by name, tolerating small spelling mistakes.
///
/// Firestore has no fuzzy search, and the whole catalogue is already loaded
/// by TrailViewModel, so the ranking is done here on that list.
class TrailSearch {
  TrailSearch._();

  /// Lower-case, remove accents, keep only letters and digits.
  static String normalize(String s) {
    const from = 'Ã Ã¡Ã¢Ã£Ã¤Ã¥Ã§Ã¨Ã©ÃªÃ«Ã¬Ã­Ã®Ã¯Ã±Ã²Ã³Ã´ÃµÃ¶Ã¹ÃºÃ»Ã¼Ã½Ã¿';
    const to = 'aaaaaaceeeeiiiinooooouuuuyy';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch);
    }
    return b
        .toString()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
  }

  /// Edit distance (insert, delete, replace, swap of two letters).
  static int distance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    final d = List.generate(a.length + 1, (_) => List.filled(b.length + 1, 0));
    for (var i = 0; i <= a.length; i++) {
      d[i][0] = i;
    }
    for (var j = 0; j <= b.length; j++) {
      d[0][j] = j;
    }
    for (var i = 1; i <= a.length; i++) {
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        var best = [
          d[i - 1][j] + 1,
          d[i][j - 1] + 1,
          d[i - 1][j - 1] + cost,
        ].reduce((x, y) => x < y ? x : y);
        if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) {
          final t = d[i - 2][j - 2] + 1;
          if (t < best) best = t;
        }
        d[i][j] = best;
      }
    }
    return d[a.length][b.length];
  }

  /// Mistakes allowed for a word of this length.
  static int _allowed(int len) => len >= 8 ? 2 : (len >= 4 ? 1 : 0);

  /// Score of one query word against one trail word. 0 = no match.
  static double _wordScore(String q, String w) {
    if (q == w) return 3;
    if (q.length >= 2 && w.startsWith(q)) return 2.5;
    if (q.length >= 3 && w.contains(q)) return 2;
    final allowed = _allowed(q.length);
    if (allowed > 0 && distance(q, w) <= allowed) return 1.5;
    // A typo in the first letters of a longer word: compare the prefix.
    if (allowed > 0 && w.length > q.length &&
        distance(q, w.substring(0, q.length)) <= allowed) {
      return 1.2;
    }
    return 0;
  }

  /// Total score of a trail for [query]. 0 means the trail does not match.
  /// Every word the user typed has to match something.
  static double score(TrailModel t, String query) {
    final qWords = normalize(query).split(' ').where((w) => w.isNotEmpty).toList();
    if (qWords.isEmpty) return 0;

    final nameWords = normalize(t.name).split(' ');
    final otherWords = <String>[
      ...normalize('${t.region} ${t.subtitle} ${t.activity}').split(' '),
      ...t.tags.expand((x) => normalize(x).split(' ')),
    ];
    final aliasWords = t.aliases.expand((a) => normalize(a).split(' ')).toList();

    var total = 0.0;
    for (final q in qWords) {
      var best = 0.0;
      for (final w in nameWords) {
        final s = _wordScore(q, w) * 1.5; // name matches count most
        if (s > best) best = s;
      }
      for (final w in aliasWords) {
        final s = _wordScore(q, w) * 1.3;
        if (s > best) best = s;
      }
      for (final w in otherWords) {
        final s = _wordScore(q, w);
        if (s > best) best = s;
      }
      if (best == 0) return 0;
      total += best;
    }

    // Bonus when the whole phrase appears in the name or an alias.
    final phrase = qWords.join(' ');
    if (normalize(t.name).contains(phrase) ||
        t.aliases.any((a) => normalize(a).contains(phrase))) {
      total += 2;
    }
    return total;
  }

  /// Matching trails, best match first. Ties keep the original order.
  static List<TrailModel> rank(List<TrailModel> trails, String query) {
    final scored = <MapEntry<TrailModel, double>>[];
    for (final t in trails) {
      final s = score(t, query);
      if (s > 0) scored.add(MapEntry(t, s));
    }
    // List.sort is not stable, so order ties by position explicitly.
    final index = {for (var i = 0; i < trails.length; i++) trails[i].id: i};
    scored.sort((a, b) {
      final c = b.value.compareTo(a.value);
      return c != 0 ? c : index[a.key.id]!.compareTo(index[b.key.id]!);
    });
    return [for (final e in scored) e.key];
  }
}
