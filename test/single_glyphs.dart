import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

Iterable<Inscription> singleGlyphs() sync* {
  for (final action in HeatAction.values) {
    for (final source
        in action == HeatAction.transfer ? Property.heatTargets : [null]) {
      for (final target in Property.heatTargets) {
        for (final reach in Spell.reaches) {
          yield Inscription.assembled((
            action: action,
            source: source,
            target: target,
            reach: reach,
          ));
        }
      }
    }
  }
  for (final action in PhysicalAction.values) {
    for (final target
        in action.needsReach ? NibForm.frost.targets(action) : [null]) {
      for (final reach in action.needsReach ? Spell.reaches : [null]) {
        yield Inscription.assembled((
          action: action,
          source: null,
          target: target,
          reach: reach,
        ));
      }
    }
  }
}

// Runs every [stride]th glyph from [first] and names those that escape.
List<String> _escapes(Level level, int first, int stride) {
  final escapes = <String>[];
  for (final (i, mark) in singleGlyphs().indexed) {
    if (i % stride != first) continue;
    final a = Attempt(level, [mark]);
    while (a.outcome == null && a.step < forecastSteps) {
      a.advance();
    }
    if (a.outcome == Outcome.escaped) escapes.add(mark.label);
  }
  return escapes;
}

/// Tries every glyph alone for the whole forecast. Flutter only runs separate
/// files in parallel, so share the runs of one room between isolates.
Future<void> expectNoSingleGlyphEscapes(Level level) async {
  final workers = (Platform.numberOfProcessors ~/ 2).clamp(1, 8);
  final escapes = await Future.wait([
    for (var i = 0; i < workers; i++)
      Isolate.run(() => _escapes(level, i, workers)),
  ]);
  expect(escapes.expand((e) => e), isEmpty, reason: level.title);
}
