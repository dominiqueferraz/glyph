// bin/flutter test --no-pub tool/spark_audit.dart -r expanded
// R: play number, room, unique strips, unresolved at the forecast limit.
// E: cheapest observed escape for each signature, in replay notation.
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/deepworks_test.dart' show marks;
import '../test/star_programs.dart' show sparkRoutes;
import 'glyph_choices.dart' show choices, tag;
import 'room_scores.dart' show Route;

final sparkCodes = [
  '1',
  '2',
  '3',
  'D',
  for (final p in [
    'P',
    'L',
    'PH',
    'LH',
    'PE',
    'LE',
    'PA',
    'LA',
    'PI',
    'LI',
    'C',
    'Q',
    'W',
  ])
    for (final d in ['r', 'l', 'x', 'u', 'd', 'z', 'c', 'e', 'q', '']) '$p$d',
];

String search(Level l) {
  final base = sparkRoutes[l]!.split(' ');
  final pool = sparkCodes;
  final vocabulary = pool.map((m) => tag(marks(m).single)).toSet();
  if (vocabulary.length != pool.length ||
      !vocabulary.containsAll(choices(l).map(tag))) {
    throw StateError(l.title);
  }
  final seen = <String>{};
  final results = <String, (int, String)>{};
  int limits = 0;
  void probe(List<String> s) {
    final code = s.join(' ');
    if (!seen.add(code)) return;
    final r = Route(Attempt.diagnostic(l, marks(code)))..play();
    if (r.a.outcome == null) limits++;
    if (r.a.outcome != Outcome.escaped) return;
    final line = 'E|${l.number}|${r.complexity}|$code|${r.signature}';
    if (r.complexity < (results[r.signature]?.$1 ?? 100)) {
      results[r.signature] = (r.complexity, line);
    }
  }

  probe(base);
  if (results.isEmpty) throw StateError("Reference failed: ${l.title}");
  probe([]);
  for (final m in pool) {
    probe([m]);
  }
  for (var i = 0; i < base.length; i++) {
    for (final m in pool) {
      probe([...base]..[i] = m);
    }
  }
  for (var mask = 1; mask < 1 << base.length; mask++) {
    final sub = [
      for (var i = 0; i < base.length; i++)
        if ((mask >> i).isOdd) base[i],
    ];
    probe(sub);
    // A scoop at release can separate submerged stores early.
    if (sub.length < l.slots) probe(['Cx', ...sub]);
  }
  if (base.length < l.slots) {
    for (var i = 0; i <= base.length; i++) {
      for (final m in pool) {
        probe([...base]..insert(i, m));
      }
    }
  }
  for (var i = 0; i < base.length; i++) {
    for (var j = 0; j < base.length; j++) {
      final b = [...base];
      b.insert(j, b.removeAt(i));
      probe(b);
    }
  }
  return [
    'R|${l.number}|${l.name}|${seen.length}|$limits',
    ...results.values.map((e) => e.$2),
  ].join('\n');
}

void main() {
  test('search Spark', () async {
    final levels = Level.campaign.where((l) => l.spark).toList();
    Future<void> worker() async {
      while (levels.isNotEmpty) {
        final l = levels.removeLast();
        stdout.writeln(await Isolate.run(() => search(l)));
      }
    }

    await Future.wait(List.generate(10, (_) => worker()));
  }, timeout: const Timeout(Duration(hours: 1)));
}
