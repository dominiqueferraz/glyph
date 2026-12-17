import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/recognizer.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';

List<Offset> trace(GlyphStroke symbol) {
  final path = strokePath(symbol).computeMetrics().single;
  return [
    for (var i = 0; i <= 72; i++)
      path.getTangentForOffset(path.length * i / 72)!.position * 4,
  ];
}

void main() {
  for (final form in PipForm.values) {
    test(
      '${form.name} uses the same action and reach in Draw and Assemble',
      () {
        void check(Composition expected, List<GlyphStroke> strokes) {
          final drawn = Inscription.drawn(
            strokes.map(trace).toList(),
            form: form,
          );
          expect(drawn.parts, expected, reason: strokes.toString());
          final actual = drawn.compile()!;
          final assembled = Inscription.assembled(expected).compile()!;
          expect(actual.action, assembled.action);
          expect(actual.reach, assembled.reach);
          expect(actual.target, assembled.target);
          expect(actual.source, assembled.source);
        }

        for (final action in PhysicalAction.values) {
          for (final reach in action.needsReach ? Spell.reaches : [null]) {
            for (final target in <Property?>[
              null,
              if (action == PhysicalAction.push ||
                  action == PhysicalAction.pull)
                Property.heavy,
            ]) {
              check(
                (action: action, reach: reach, source: null, target: target),
                [
                  action.stroke,
                  if (target != null) GlyphStroke.heavy,
                  if (reach != null) reach.stroke,
                ],
              );
            }
          }
        }
        for (final reach in Spell.reaches) {
          if (form == PipForm.spark) {
            check(
              (
                action: HeatAction.give,
                source: null,
                target: Property.chargeable,
                reach: reach,
              ),
              [GlyphStroke.give, reach.stroke],
            );
            for (final action in [HeatAction.take, HeatAction.transfer]) {
              expect(
                parseGlyph([
                  action.stroke,
                  if (action == HeatAction.transfer) GlyphStroke.hot,
                  GlyphStroke.liquid,
                  reach.stroke,
                ], form: form),
                isNull,
              );
            }
            continue;
          }
          for (final action in [HeatAction.give, HeatAction.take]) {
            for (final target in Property.heatTargets) {
              check(
                (action: action, source: null, target: target, reach: reach),
                [action.stroke, target.stroke, reach.stroke],
              );
            }
          }
          final transfer = parseGlyph([
            GlyphStroke.transfer,
            GlyphStroke.hot,
            GlyphStroke.meltable,
            reach.stroke,
          ], form: form);
          expect(transfer, (
            action: HeatAction.transfer,
            source: Property.hot,
            target: Property.meltable,
            reach: reach,
          ));
        }
      },
    );
  }
  const heat = GlyphStroke.give;
  const peaks = GlyphStroke.flammable;
  const ring = GlyphStroke.nearby;
  test(
    'two material signs before the action suggest Transfer even in Thin Glass',
    () {
      final lines = [
        InkStroke([
          for (final point in trace(GlyphStroke.hot))
            point - const Offset(200, 0),
        ]),
        InkStroke(trace(GlyphStroke.meltable)),
        InkStroke(trace(GlyphStroke.ahead)),
      ];
      final attempt = Attempt(Level.thinGlass, [
        Inscription.fromStrokes(lines),
      ]);
      expect(attempt.correctionFor(0), 'Add a horizontal wave for Transfer.');
      for (final action in [GlyphStroke.give, GlyphStroke.take]) {
        expect(
          [...lines, InkStroke(trace(action))].nextStep,
          DrawingStep.conflict,
        );
      }
      lines.add(InkStroke(trace(GlyphStroke.transfer)));
      final rule = Inscription.fromStrokes(lines).compile()!;
      expect(rule.source, Property.hot);
      expect(rule.target, Property.meltable);
    },
  );

  test('all targets and reaches compose independently of stroke order', () {
    for (final action in [HeatAction.give, HeatAction.take]) {
      for (final target in Property.heatTargets) {
        for (final (symbol, reach) in [
          for (final r in Spell.reaches) (r.stroke, r),
          (GlyphStroke.bracket, Spell.nearby),
        ]) {
          final set = [action.stroke, target.stroke, symbol];
          final drawn = Inscription.drawn(set.map(trace).toList());
          expect(drawn.parts, (
            action: action,
            source: null,
            target: target,
            reach: reach,
          ));
          final rule = drawn.compile()!;
          expect(rule.action, action);
          expect(rule.target, target);
          expect(rule.reach, reach);
          for (final a in set) {
            for (final b in set.where((b) => b != a)) {
              final c = set.singleWhere((c) => c != a && c != b);
              final result = Inscription.drawn([
                trace(a),
                trace(b).reversed.toList(),
                trace(c),
              ]);
              expect(result.parts, (
                action: action,
                source: null,
                target: target,
                reach: reach,
              ));
            }
          }
        }
      }
    }
  });

  test(
    'Transfer reads the left and right materials in either drawing order',
    () {
      for (final source in Property.heatTargets) {
        for (final target in Property.heatTargets) {
          for (final reach in Spell.reaches) {
            final left = [
              for (final point in trace(source.stroke))
                point - const Offset(200, 0),
            ];
            final right = trace(target.stroke);
            final wave = trace(GlyphStroke.transfer);
            final boundary = trace(reach.stroke);
            for (final ink in [
              [left, wave, right, boundary],
              [boundary, right, left, wave],
            ]) {
              final mark = Inscription.drawn(ink);
              expect(mark.parts, (
                action: HeatAction.transfer,
                source: source,
                target: target,
                reach: reach,
              ));
              expect(mark.compile()!.source, source);
              expect(mark.compile()!.target, target);
            }
          }
        }
      }
    },
  );

  test(
    'a missing or ambiguous source cannot silently select a heat supply',
    () {
      final onlyTarget = [
        trace(GlyphStroke.transfer),
        trace(ring),
        trace(GlyphStroke.liquid),
      ];
      expect(Inscription.drawn(onlyTarget).compile(), isNull);
      expect(
        Inscription.drawn([...onlyTarget, trace(GlyphStroke.hot)]).compile(),
        isNull,
      );
      const incomplete = Inscription.assembled((
        action: HeatAction.transfer,
        source: null,
        target: Property.liquid,
        reach: Spell.nearby,
      ));
      expect(incomplete.compile(), isNull);
    },
  );

  test('every stroke has its own reading even after a miss or a conflict', () {
    final glyph = Inscription.drawn([
      trace(heat),
      const [Offset.zero],
      trace(peaks),
      trace(GlyphStroke.liquid),
      trace(ring),
    ]);
    expect(glyph.compile(), isNull);
    expect(glyph.ink!.map((s) => s.symbol), [
      heat,
      null,
      peaks,
      GlyphStroke.liquid,
      ring,
    ]);
  });

  test('no partial reading, silent corrections or discarded extra strokes', () {
    for (final symbols in <List<GlyphStroke?>>[
      [],
      [heat],
      [peaks, ring],
      [heat, ring],
      [heat, peaks],
      for (final extra in [
        null,
        heat,
        GlyphStroke.take,
        GlyphStroke.transfer,
        peaks,
        GlyphStroke.liquid,
        GlyphStroke.ahead,
      ])
        [heat, peaks, ring, extra],
      [ring, ring, ring, peaks, heat],
    ]) {
      expect(parseGlyph(symbols), isNull);
    }
    expect(parseGlyph([ring, peaks, ring, heat])?.reach, Spell.nearby);
  });

  test('handwritten Siphon marks work in reverse slot order', () {
    final run = Attempt(Level.siphon, [
      for (final target in [GlyphStroke.meltable, GlyphStroke.liquid])
        Inscription.drawn([
          trace(target),
          if (target == GlyphStroke.liquid)
            [
              for (final point in trace(GlyphStroke.hot))
                point - const Offset(200, 0),
            ],
          trace(GlyphStroke.ahead),
          trace(target == GlyphStroke.liquid ? GlyphStroke.transfer : heat),
        ]),
    ]);
    final used = <Rule>{};
    while (run.outcome == null && run.step < 30 * HeatEngine.hz) {
      run.advance();
      used.addAll(run.casts.map((c) => c.rule));
    }
    expect(used, containsAll(run.program));
    expect(run.outcome, Outcome.escaped);
  });

  test('a nonmatching rule costs nothing in First Light', () {
    final run = Attempt(Level.firstLight, [
      const Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.liquid,
        reach: Spell.nearby,
      )),
    ]);
    while (run.step < 1000 && run.outcome == null) {
      run.advance();
      expect(run.casts, isEmpty);
    }
    expect(run.outcome, Outcome.stalled);
    expect(run.step, 0);
    expect(run.heat, 10);
  });

  test(
    'an unreadable glyph in either slot cannot suppress a valid neighbor',
    () {
      final invalid = Inscription.drawn(const [
        [Offset.zero],
      ]);
      const liquid = Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.liquid,
        reach: Spell.nearby,
      ));
      for (final marks in [
        [invalid, liquid],
        [liquid, invalid],
      ]) {
        final run = Attempt(Level.siphon, marks);
        while (run.outcome == null && run.step < 900 && run.casts.isEmpty) {
          run.advance();
        }
        expect(
          run.program.single,
          same(run.instructions[marks.indexOf(liquid)]),
        );
        expect(run.casts.single.rule, same(run.program.single));
        expect(run.casts.single.transfers, {
          run.waters[0]: 2 * quanta,
          run.waters[1]: 2 * quanta,
        });
      }
    },
  );
}
