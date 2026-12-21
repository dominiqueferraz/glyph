// bin/flutter test --no-pub tool/transfer_audit.dart -r expanded
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/thaw_test.dart' show totals;
import 'glyph_choices.dart';

String inspectTransfers(Level level) {
  final lines = <String>[];
  for (final m in choices(
    level,
  ).where((m) => m.parts!.source == Property.liquid)) {
    final a = Attempt.diagnostic(level, [m]);
    final (energy, mass) = totals(a);
    try {
      while (a.outcome == null && a.step < forecastSteps) {
        a.advance();
        if (a.step % HeatEngine.beat != 0 && a.outcome == null) continue;
        final (e, v) = totals(a);
        if ((e - energy).abs() > 1e-6 ||
            (v - mass).abs() > 1e-6 ||
            a.bodies.any(
              (b) => b.liquidUnits < 0 || b.iceDepth > 1 || b.heat < 0,
            )) {
          throw StateError(
            'energy delta ${e - energy}, mass delta ${v - mass}',
          );
        }
      }
      if (a.outcome == Outcome.escaped) {
        lines.add('WIN ${level.name} ${tag(m)} ${a.step}');
      }
    } catch (e) {
      lines.add('CHECK ${level.name} ${tag(m)} ${a.step} $e');
    }
  }
  return lines.join('\n');
}

void main() {
  test('liquid transfers conserve heat and mass', () async {
    final levels = Level.campaign.where((l) => !l.spark).toList();
    var errors = 0;
    Future<void> worker() async {
      while (levels.isNotEmpty) {
        final level = levels.removeAt(0);
        final result = await Isolate.run(() => inspectTransfers(level));
        if (result.isNotEmpty) stdout.writeln(result);
        if (result.contains('CHECK')) errors++;
      }
    }

    await Future.wait(List.generate(6, (_) => worker()));
    expect(errors, 0);
  }, timeout: const Timeout(Duration(minutes: 40)));
}
