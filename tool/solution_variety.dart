// bin/test --no-pub -r expanded tool/solution_variety.dart
// Pass --dart-define=BALANCED=true to use the revised solution tree.
// Pass --dart-define=ROOMS=82,83,... to limit destination rooms.
// Pass --dart-define=ORDER_LIMIT=720 to test every order through six slots.
// Pass --dart-define=REPLAY_SECONDS=1800 to extend only earlier-strip trials.
// Pass --dart-define=BEFORE=82 to freeze the source pool at rooms 1..81.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';

import '../test/campaign_test.dart' as baseline show programs;
import 'glyph_choices.dart' show key, tag;
import 'room_scores.dart' show Route;
import 'solution_changes.dart' show revisedPrograms;

final programs = const bool.fromEnvironment('BALANCED')
    ? revisedPrograms()
    : baseline.programs;

typedef Strip = List<Inscription>;

Iterable<Strip> orders(Strip strip) sync* {
  if (strip.isEmpty) {
    yield [];
    return;
  }
  final seen = <String>{};
  for (final (i, mark) in strip.indexed) {
    if (!seen.add(tag(mark))) continue;
    for (final rest in orders([...strip]..removeAt(i))) {
      yield [mark, ...rest];
    }
  }
}

bool eligible(Level level, Strip strip) =>
    strip.length <= level.slotCount &&
    strip.every((mark) {
      final p = mark.parts!;
      return level.introducesAction(p.action!) &&
          [
            p.source,
            p.target,
          ].whereType<Property>().every(level.introducesTarget) &&
          (p.reach == null ||
              p.reach == Spell.ahead ||
              level.reached(Level.firstLight));
    });

Map<String, Object> measure(
  Level level,
  Map<String, Strip> earlier, {
  int cap = const int.fromEnvironment('ORDER_LIMIT', defaultValue: 120),
}) {
  const seconds = int.fromEnvironment(
    'REPLAY_SECONDS',
    defaultValue: forecastSteps ~/ HeatEngine.hz,
  );
  const replaySteps = seconds * HeatEngine.hz;
  if (replaySteps < forecastSteps) {
    throw ArgumentError('REPLAY_SECONDS must cover the forecast window');
  }
  final extended = <String, String>{};
  final outcomes = <String, Outcome?>{};
  final families = <String>{};
  // Large steam clouds make retaining every particle at every cast costly.
  // Limit only the offline audit. A stopped replay has no proven outcome.
  final limitedByMist = <String>{};
  Attempt forecast(Strip strip, {bool earlierStrip = false}) {
    final run = Attempt.diagnostic(level, strip);
    var particles = 0;
    final limit = earlierStrip ? replaySteps : forecastSteps;
    while (run.outcome == null && run.step < limit) {
      run.advance();
      if (run.step % HeatEngine.beat == 0) particles += run.mist.length;
      if (run.outcome == null && particles >= 1000000) {
        limitedByMist.add(key(strip));
        break;
      }
    }
    return run;
  }

  Outcome? play(Strip strip) =>
      outcomes.putIfAbsent(key(strip), () => forecast(strip).outcome);

  final borrowed = <String>[];
  final unresolved = <String>[];
  var tried = 0, open = 0;
  for (final e in earlier.entries) {
    if (!eligible(level, e.value)) continue;
    tried++;
    final run = forecast(e.value, earlierStrip: true);
    // Preserve the short horizon for deletions and permutations, even
    // when an identical earlier strip gets an extended replay.
    final pastForecast = run.step > forecastSteps;
    outcomes[e.key] = pastForecast ? null : run.outcome;
    if (pastForecast) extended[e.key] = run.outcome?.name ?? 'open';
    final outcome = run.outcome;
    if (outcome == null) {
      open++;
      unresolved.add(e.key);
    }
    if (outcome == Outcome.escaped) borrowed.add(e.key);
  }
  final results = <Map<String, Object>>[];
  for (final reference in programs[level]!) {
    final strip = reference.where((g) => !g.isEmpty).toList();
    final route = Route(Attempt.diagnostic(level, strip))..play();
    expect(route.a.outcome, Outcome.escaped, reason: level.title);
    outcomes[key(strip)] = Outcome.escaped;
    families.add(route.signature);
    final cuts = <String>[];
    // Compare the complete winning program with each one-slot deletion.
    // A run still in progress is never counted as proof of necessity.
    for (var i = 0; i < strip.length; i++) {
      final result = play([...strip]..removeAt(i));
      cuts.add(result?.name ?? 'open');
    }
    var swapped = 0, otherWins = 0, unknown = 0;
    for (final candidate in orders(strip).skip(1).take(cap)) {
      swapped++;
      final result = play(candidate);
      if (result == Outcome.escaped) otherWins++;
      if (result == null) unknown++;
    }
    results.add({
      'necessary': !cuts.contains('open') && !cuts.contains('escaped'),
      'strip': key(strip),
      'deletions': cuts,
      'otherOrders': swapped,
      'otherWins': otherWins,
      'openOrders': unknown,
      'limited': swapped == cap && orders(strip).skip(cap + 1).isNotEmpty,
      'exit': route.exit,
      'signature': route.signature,
    });
  }
  return {
    'number': level.number,
    'name': level.title,
    'tried': tried,
    'open': open,
    if (limitedByMist.isNotEmpty) 'limitedByMist': limitedByMist.toList(),
    if (replaySteps > forecastSteps) ...{
      'replaySeconds': seconds,
      'extended': extended,
    },
    'borrowed': borrowed,
    'unresolved': unresolved,
    'families': families.length,
    'routes': results,
  };
}

Map<String, Strip> earlierStrips(Level level, {int before = 1000}) {
  final earlier = <String, Strip>{};
  for (final l in Level.campaign) {
    if (l.number >= level.number || l.number >= before) break;
    if (l.form != level.form) continue;
    for (final strip in programs[l]!) {
      final marks = strip.where((m) => !m.isEmpty).toList();
      earlier[key(marks)] = marks;
    }
  }
  return earlier;
}

void main() {
  const selected = String.fromEnvironment('ROOMS');
  const before = int.fromEnvironment('BEFORE', defaultValue: 1000);
  final rooms = selected.isEmpty
      ? Level.campaign.map((l) => l.number).toSet()
      : selected.split(',').map(int.parse).toSet();
  if (!Level.campaign.map((l) => l.number).toSet().containsAll(rooms)) {
    throw ArgumentError('Unknown campaign room');
  }
  for (final level in Level.campaign.where((l) => rooms.contains(l.number))) {
    test('solution variety in ${level.number} ${level.title}', () {
      final earlier = earlierStrips(level, before: before);
      stdout.writeln('VARIETY|${jsonEncode(measure(level, earlier))}');
    }, timeout: const Timeout(Duration(minutes: 15)));
  }
}
