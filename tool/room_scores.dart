// bin/flutter test --no-pub tool/room_scores.dart -r expanded
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;

// Keep the suffix of distinct cells. A reversal can start a later circuit.
class Walk {
  final path = <(int, int)>[];
  int size = 0;
  void sample(Attempt a) {
    final cell = (a.x.floor(), a.y.floor());
    if (path.isNotEmpty && path.last == cell) return;
    final i = path.indexOf(cell);
    if (i >= 0) {
      if (path.length - i >= 4) size = math.max(size, path.length - i);
      path.removeRange(0, i + 1);
    }
    path.add(cell);
  }
}

class Route {
  Route(this.a);
  final Attempt a;
  final walk = Walk();
  final actions = <String>{};
  final contacts = <String>{};
  final destinations = <Rule, Set<String>>{};
  final opened = <(int, int)>{};
  bool get switched => destinations.values.any((set) => set.length > 1);
  String get exit => a.escapedThrough?.toString() ?? 'top ${a.x.floor()}';
  String get signature =>
      [exit, walk.size > 0, opened, (contacts.toList()..sort())].join('/');
  int get complexity =>
      a.program.length +
      actions.length +
      (a.program.any(
            (r) =>
                r.action is PhysicalAction &&
                (r.action as PhysicalAction).beats > 0,
          )
          ? 1
          : 0);
  void record(Rule r, String cells) {
    actions.add(r.action.label);
    contacts.add('${r.action.label} $cells');
    destinations.putIfAbsent(r, () => {}).add(cells);
  }

  void play({int maxSteps = forecastSteps}) {
    walk.sample(a);
    while (a.outcome == null && a.step < maxSteps) {
      a.advance();
      walk.sample(a);
      if (a.step % HeatEngine.beat != 0) continue;
      for (final c in a.casts) {
        if (c.amount == 0) continue;
        final targets = [
          for (final e in c.transfers.entries)
            if (e.value != 0) a.cellsIndex(e.key),
        ]..sort();
        record(
          c.rule,
          '${c.donor == null ? "Nib" : a.cellsIndex(c.donor!)} > $targets',
        );
      }
      for (final e in a.interactions.entries) {
        if (a.stores?.transfers[e.key] case final pair?) {
          record(e.key, '${pair.$1} > ${pair.$2}');
          continue;
        }
        final op = e.key.action;
        if (op == PhysicalAction.drop) {
          actions.add(op.label);
          contacts.add(op.label);
          continue;
        }
        record(e.key, '${e.value.$1.floor()},${e.value.$2.floor()}');
      }
      if (a.circuit case final circuit?) {
        for (final pair in circuit.coils.entries) {
          if (!pair.value.solid) opened.add(pair.key);
        }
      }
    }
  }
}

extension on Attempt {
  String cellsIndex(ThermalCell c) => c is Body
      ? 'b${bodies.indexOf(c)}'
      : 's${sources.indexOf(c as HeatSource)}';
}

void main() {
  test('compare verified route families', () {
    var strips = 0, familiesTotal = 0, alternatives = 0, outlets = 0;
    // A new loop is welcome. Keep the existing detours playable by save ID.
    const retainedLoops = {
      Level.undercroft,
      Level.shuttle,
      Level.rainRoom,
      Level.ballast,
      Level.saltWheel,
      Level.roundAgain,
      Level.returnSpan,
      Level.ebbReturn,
      Level.runout,
      Level.rootLoop,
      Level.oldFooting,
    };
    final circuits = <int>[];
    int? previous;
    var pageCost = 0, pageVariety = 0, pageAlternatives = 0;
    var lastPageCost = 0;
    for (final l in Level.campaign) {
      final routes = <Route>[];
      for (final strip in programs[l]!) {
        final r = Route(Attempt.diagnostic(l, strip))..play();
        expect(r.a.outcome, Outcome.escaped, reason: l.title);
        routes.add(r);
      }
      final exits = routes.map((r) => r.exit).toSet().length;
      final families = routes.map((r) => r.signature).toSet().length;
      final loop = routes.any((r) => r.walk.size >= 4);
      final change = routes.any((r) => r.switched);
      final complexity = routes.map((r) => r.complexity).reduce(math.min);
      final variety =
          math.min<int>(3, families - 1) +
          math.min<int>(2, exits - 1) +
          (loop ? 2 : 0) +
          (change ? 1 : 0);
      strips += routes.length;
      familiesTotal += families;
      outlets += exits;
      if (families > 1) alternatives++;
      if (retainedLoops.contains(l)) {
        expect(loop, isTrue, reason: '${l.title} lost its circuit');
      }
      if (loop) circuits.add(l.number);
      expect(complexity, l.complexity, reason: l.title);
      if (previous != null && complexity >= previous + 4) {
        stdout.writeln('RISE|${l.title}|$previous → $complexity');
      }
      previous = complexity;
      pageCost += complexity;
      pageVariety += variety;
      if (families > 1) pageAlternatives++;
      if (l.number % 10 == 0) {
        final page = '${l.number - 9}–${l.number}';
        stdout.writeln(
          'PAGE|$page|${pageCost / 10}|${pageVariety / 10}|$pageAlternatives',
        );
        expect(pageCost, greaterThanOrEqualTo(lastPageCost), reason: page);
        lastPageCost = l.number % 50 == 0 ? 0 : pageCost;
        pageCost = pageVariety = pageAlternatives = 0;
      }
      stdout.writeln(
        'SCORE|${l.numberLabel} ${l.title}|$complexity|$variety|${routes.length}|$families|$exits|${loop ? "yes" : "–"}|${change ? "yes" : "–"}',
      );
    }
    stdout.writeln(
      '$strips strips, $familiesTotal families, $alternatives rooms with alternatives, $outlets outlets, circuits in $circuits',
    );
  }, timeout: const Timeout(Duration(minutes: 8)));
}
