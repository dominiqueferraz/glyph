// Run explicitly with bin/flutter test tool/vocabulary_review.dart -r expanded.
// These are escape comparisons, not assertions about optimal solutions.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import '../test/deepworks_test.dart' show marks;
import '../test/star_programs.dart' show sparkRoutes;

String code(Rule r, {bool direction = true}) {
  final act = r.action;
  String prop(Property? p) => p == null ? '' : p.name[0].toUpperCase();
  final tag = act is HeatAction
      ? ['G', 'A', 'T'][act.index] + prop(r.source) + prop(r.target)
      : switch (act) {
          PhysicalAction.push => 'P',
          PhysicalAction.pull => 'L',
          PhysicalAction.pickUp => 'C',
          PhysicalAction.drop => 'D',
          _ => '${(act as PhysicalAction).beats}',
        };
  return tag +
      switch (r.target) {
        Property.heavy => 'H',
        Property.looseOrHeavy => 'A',
        Property.looseWet => 'W',
        Property.looseElectrical => 'E',
        _ => '',
      } +
      (!direction
          ? ''
          : switch (r.reach) {
              Spell.ahead => '·',
              Spell.nearby => 'x',
              Spell.empty => '',
              _ => '↑↗→↘↓↙←↖'[Spell.directions.indexOf(r.reach)],
            });
}

void main() {
  test('trace reference strips', () {
    for (final l in Level.values) {
      final rows = <String>[];
      final thermal = <String>{};
      for (final program in programs[l]!) {
        final a = Attempt.diagnostic(l, program);
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
          if (a.step % HeatEngine.beat != 0) continue;
          for (final cast in a.casts) {
            if (cast.amount == 0) continue;
            final tag = code(cast.rule, direction: false);
            thermal.add(tag);
          }
        }
        expect(a.outcome, Outcome.escaped, reason: l.title);
        rows.add(a.program.map((r) => code(r)).join(' '));
      }
      String finish(List<Inscription> strip) {
        final a = Attempt.diagnostic(l, strip);
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
        }
        return a.outcome?.name ?? 'limit';
      }

      final cross = <String>[], cutoffs = <String>[];
      final probes = l.frost
          ? [
              for (final dir in [
                'u',
                'e',
                'r',
                'c',
                'd',
                'z',
                'l',
                'q',
                'x',
                '',
              ])
                'GL$dir AM',
            ]
          : l.spark
          ? sparkRoutes.values.toSet().toList()
          : <String>[];
      for (final s in probes) {
        final m = marks(s);
        if (m.length > l.slotCount) continue;
        final end = finish(m);
        if (end == 'escaped') cross.add(s);
        if (end == 'limit') cutoffs.add(s);
      }
      final original = programs[l]!.first;
      final alt = [
        for (final m in original)
          if (m.reach == Spell.empty)
            m
          else
            Inscription.assembled((
              action: m.parts!.action,
              source: m.parts!.source,
              target: m.parts!.target,
              reach: Spell.nearby,
            )),
      ];
      final result =
          original.any((m) => m.reach != Spell.empty && m.reach != Spell.nearby)
          ? finish(alt)
          : 'same';
      stdout.writeln(
        '${l.number} ${l.title} | ${rows.length} routes | ${rows.first} | Nearby $result | thermal casts $thermal | other escapes $cross | timeouts $cutoffs',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 8)));
  test('compare alternatives', () {
    // Replace one direct transfer per trial. Leave every other slot alone.
    for (final level in Level.values.where((l) => !l.frost && !l.spark)) {
      for (final (i, original) in programs[level]!.indexed) {
        if (original.length >= level.slotCount) continue;
        for (final (j, m) in original.indexed) {
          final r = m.compile()!;
          if (r.action != HeatAction.transfer || r.source != Property.hot) {
            continue;
          }
          final strip = [...original]
            ..replaceRange(j, j + 1, [
              const Inscription.assembled((
                action: HeatAction.take,
                source: null,
                target: Property.hot,
                reach: Spell.nearby,
              )),
              Inscription.assembled((
                action: HeatAction.give,
                source: null,
                target: r.target,
                reach: r.reach,
              )),
            ]);
          final a = Attempt.diagnostic(level, strip);
          while (a.outcome == null && a.step < forecastSteps) {
            a.advance();
          }
          stdout.writeln('SPLIT ${level.number} $i $j ${a.outcome} ${a.taken}');
        }
      }
    }
    // Compare all one- and two-slot programs over a fixed movement alphabet.
    for (final l in [Level.firstContact, Level.falseTwin]) {
      const tokens = [
        'Pr',
        'Pl',
        'Px',
        'PHx',
        'Lr',
        'Ll',
        'Lx',
        'LHx',
        '1',
        '2',
        '3',
      ];
      final wins = <String>[], limits = <String>[];
      for (final a in tokens) {
        for (final b in ['', ...tokens]) {
          final s = '$a $b'.trim();
          final run = Attempt.diagnostic(l, marks(s));
          while (run.outcome == null && run.step < 15 * HeatEngine.hz) {
            run.advance();
          }
          if (run.outcome == Outcome.escaped) wins.add(s);
          if (run.outcome == null) limits.add(s);
        }
      }
      stdout.writeln('TWIN ${l.number} ${wins.length} ${limits.length} $wins');
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
