// bin/flutter test --no-pub tool/glyph_audit.dart -r expanded
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import 'glyph_choices.dart';
import 'glyph_context.dart' show compare;
import 'room_scores.dart' show Route;

String examine(Level level) {
  final menu = choices(level).toList();
  final refs = [
    for (final strip in programs[level]!)
      strip.where((m) => !m.isEmpty).toList(),
  ];
  final known = refs.map(key).toSet();
  final signatures = <String>{};
  final verbs = <String>{};
  final hits = <String>[];
  final solo = <String, int>{}, swaps = <String, int>{};
  final contacts = <String>{};
  final seen = <String>{};
  final active = <String>{};
  final critical = <String>{};
  final errors = <String>[];
  final limits = <String>[];
  final families = <String, String>{};
  final reference = <String>[];
  Route play(List<Inscription> strip) {
    final route = Route(Attempt.diagnostic(level, strip))..play();
    if (route.a.outcome == null) limits.add(key(strip));
    return route;
  }

  for (final strip in refs) {
    final route = play(strip);
    if (route.a.outcome != Outcome.escaped) throw StateError(level.title);
    signatures.add(route.signature);
    reference.add(key(strip));
    verbs.addAll(strip.map(tag));
  }
  final idle = play([]).a.outcome;
  void probe(List<Inscription> strip, int index, bool needed, bool single) {
    final name = key(strip);
    if (!seen.add(name)) return;
    final result = single ? solo : swaps;
    try {
      final route = play(strip);
      final a = route.a;
      final status = a.outcome?.name ?? 'limit';
      result.update(status, (v) => v + 1, ifAbsent: () => 1);
      final mark = tag(strip[index]);
      if (single && route.contacts.isNotEmpty) contacts.add(mark);
      if (a.outcome != Outcome.escaped || known.contains(name)) return;
      if (single) hits.add(name);
      if (!needed) return;
      critical.add(name);
      if (!verbs.contains(mark)) active.add(name);
      if (!signatures.contains(route.signature)) {
        families.putIfAbsent(route.signature, () => name);
      }
    } catch (e) {
      errors.add('$name $e');
    }
  }

  for (final m in menu) {
    probe([m], 0, idle != null && idle != Outcome.escaped, true);
  }
  final base = refs.reduce((a, b) => a.length <= b.length ? a : b);
  if (base.length > 1) {
    for (final (i, old) in base.indexed) {
      final cut = play([...base]..removeAt(i)).a.outcome;
      for (final m in menu) {
        if (m.parts == old.parts) continue;
        if (m.reach != Spell.empty &&
            m.reach != (old.reach == Spell.empty ? Spell.nearby : old.reach)) {
          continue;
        }
        probe(
          [...base]..[i] = m,
          i,
          cut != null && cut != Outcome.escaped,
          false,
        );
      }
    }
  }
  return jsonEncode({
    'n': level.number,
    'room': level.title,
    'refs': reference,
    'base': key(base),
    'idle': idle?.name,
    'solo': solo,
    'swaps': swaps,
    'contacts': contacts.toList(),
    'hits': hits,
    'critical': critical.toList(),
    'foreign': active.toList(),
    'new': families.values.toList(),
    'errors': errors,
    'limits': limits,
  });
}

void main() {
  test('probe the playable vocabulary in every room', () async {
    const select = String.fromEnvironment('ROOMS');
    const skip = String.fromEnvironment('SKIP');
    final levels = Level.campaign.reversed
        .where(
          (l) =>
              (select.isEmpty || select.split(',').contains(l.name)) &&
              !skip.split(',').contains(l.name),
        )
        .toList();
    var next = 0;
    Future<void> worker() async {
      while (next < levels.length) {
        final l = levels[next++];
        final record = await Isolate.run(() => examine(l));
        stdout.writeln('AUDIT|$record');
        expect(jsonDecode(record)['errors'], isEmpty);
        if (const bool.fromEnvironment('CONTEXT')) {
          final context = await Isolate.run(() => compare(l));
          stdout.writeln('CONTEXT|$context');
        }
      }
    }

    await Future.wait(List.generate(13, (_) => worker()));
  }, timeout: const Timeout(Duration(hours: 1)));
}
