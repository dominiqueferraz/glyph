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
  test('no campaign room supplies a missing target or Transfer endpoint', () {
    for (final level in Level.campaign) {
      for (final action in <GlyphAction>[
        ...level.form.actions,
        PhysicalAction.push,
        PhysicalAction.pull,
        PhysicalAction.pickUp,
      ]) {
        final bare = Inscription.assembled((
          action: action,
          source: null,
          target: null,
          reach: Spell.right,
        ));
        expect(bare.compile(form: level.form), isNull);
        if (action == PhysicalAction.pickUp) {
          expect(level.form.targets(action), [Property.loose]);
          for (final signs in [
            [GlyphStroke.liquid],
            [GlyphStroke.loose, GlyphStroke.liquid],
          ]) {
            expect(
              parseGlyph([
                action.stroke,
                ...signs,
                GlyphStroke.right,
              ], form: level.form),
              isNull,
            );
          }
        }
        if (action == PhysicalAction.push || action == PhysicalAction.pull) {
          expect(level.form.targets(action), contains(Property.loose));
          for (final (sign, target) in [
            (
              GlyphStroke.bolt,
              level.form == NibForm.spark ? Property.electrical : null,
            ),
            (
              GlyphStroke.wet,
              level.form == NibForm.spark ? null : Property.wet,
            ),
            (GlyphStroke.liquid, null),
          ]) {
            expect(
              parseGlyph([
                action.stroke,
                sign,
                GlyphStroke.right,
              ], form: level.form)?.target,
              target,
            );
          }
        }
        expect(
          parseGlyph([action.stroke, GlyphStroke.right], form: level.form),
          isNull,
        );
        if (action == HeatAction.transfer) {
          for (final property in [
            ...level.form.targets(action),
            ...level.form.targets(action, source: true),
          ]) {
            expect(
              parseGlyph([
                action.stroke,
                ...property.signs,
                GlyphStroke.right,
              ], form: level.form),
              isNull,
            );
          }
        }
      }
    }
  });
  for (final form in NibForm.values) {
    test(
      '${form.name} uses the same action and reach in Draw and Assemble',
      () {
        void check(Composition expected, List<GlyphStroke> strokes) {
          final drawn = Inscription.drawn([
            for (final stroke in strokes)
              [
                for (final point in trace(stroke))
                  if (stroke == GlyphStroke.pressurized)
                    point - const Offset(300, 0)
                  else
                    point,
              ],
          ], form: form);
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
            for (final target
                in action.needsReach ? form.targets(action) : [null]) {
              check(
                (action: action, reach: reach, source: null, target: target),
                [
                  action.stroke,
                  if (target != null) ...target.signs,
                  if (reach != null) reach.stroke,
                ],
              );
            }
          }
        }
        for (final reach in Spell.reaches) {
          if (form.usesStores) {
            for (final action in form.actions) {
              check(
                (
                  action: action,
                  source: action == HeatAction.transfer
                      ? Property.pressurized
                      : null,
                  target: action == HeatAction.take
                      ? Property.pressurized
                      : Property.refillable,
                  reach: reach,
                ),
                [
                  action.stroke,
                  if (action == HeatAction.transfer) GlyphStroke.pressurized,
                  action == HeatAction.take
                      ? GlyphStroke.pressurized
                      : GlyphStroke.refillable,
                  reach.stroke,
                ],
              );
            }
            continue;
          }
          if (form == NibForm.spark) {
            check(
              (
                action: HeatAction.give,
                source: null,
                target: Property.chargeable,
                reach: reach,
              ),
              [GlyphStroke.give, GlyphStroke.chargeable, reach.stroke],
            );
            check(
              (
                action: HeatAction.take,
                source: null,
                target: Property.charged,
                reach: reach,
              ),
              [GlyphStroke.take, GlyphStroke.charged, reach.stroke],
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
            for (final pair in [
              [GlyphStroke.wet, GlyphStroke.flammable],
              [GlyphStroke.flammable, GlyphStroke.wet],
              [GlyphStroke.liquid, GlyphStroke.flammable],
              [GlyphStroke.flammable, GlyphStroke.liquid],
            ]) {
              check(
                (
                  action: action,
                  source: null,
                  target: Property.wetFlammable,
                  reach: reach,
                ),
                [pair.first, action.stroke, reach.stroke, pair.last],
              );
            }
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
  test('the bolt qualifies only Spark impulses and excludes Heavy', () {
    for (final form in NibForm.values) {
      for (final action in <GlyphAction>[
        ...PhysicalAction.values,
        ...HeatAction.values,
      ]) {
        final signs = [
          GlyphStroke.loose,
          GlyphStroke.bolt,
          action.stroke,
          GlyphStroke.ahead,
        ];
        final valid =
            form == NibForm.spark &&
            (action == PhysicalAction.push || action == PhysicalAction.pull);
        expect(
          parseGlyph(signs, form: form)?.target,
          valid ? Property.looseElectrical : null,
        );
        expect(parseGlyph([...signs, GlyphStroke.heavy], form: form), isNull);
      }
    }
  });

  test('recognised arch and arrow explain their conflicting reaches', () {
    final lines = [
      for (final sign in [
        GlyphStroke.give,
        GlyphStroke.ahead,
        GlyphStroke.meltable,
        GlyphStroke.downRight,
      ])
        InkStroke(trace(sign)),
    ];
    expect(lines.correction(), 'Keep either the arch or the arrow.');
    expect(Inscription.fromStrokes(lines).compile(), isNull);
  });

  const heat = GlyphStroke.give;
  const peaks = GlyphStroke.flammable;
  const ring = GlyphStroke.nearby;
  test(
    'partial glyphs explain missing roles without prescribing the action',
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
      expect(attempt.correctionFor(0), 'An action tells Nib what to do.');
      for (final action in [GlyphStroke.give, GlyphStroke.take]) {
        expect(
          [...lines, InkStroke(trace(action))].nextStep,
          DrawingStep.conflict,
        );
      }
      for (final endpoint in lines.take(2)) {
        final partial = [InkStroke(trace(GlyphStroke.transfer)), endpoint];
        expect(partial.nextStep, DrawingStep.endpoints);
        expect(
          partial.correction(),
          'Transfer reads the source on the left and the target on the right.',
        );
      }
      lines.add(InkStroke(trace(GlyphStroke.transfer)));
      final rule = Inscription.fromStrokes(lines).compile()!;
      expect(rule.source, Property.hot);
      expect(rule.target, Property.meltable);
    },
  );

  test('wet fuel requires contact even if another stroke bridges the gap', () {
    final drop = InkStroke(trace(GlyphStroke.liquid));
    final reach = InkStroke(trace(ring));
    for (final gap in [18.0, 24.0]) {
      final fuel = InkStroke([
        for (final point in trace(peaks)) point + Offset(0, 68 + gap),
      ]);
      for (final action in [GlyphStroke.give, GlyphStroke.take]) {
        final wave = InkStroke([
          for (final point in trace(action)) point + const Offset(0, 140),
        ]);
        for (final lines in [
          [drop, wave, reach, fuel],
          [fuel, reach, wave, drop],
        ]) {
          final rule = Inscription.fromStrokes(lines).compile();
          if (gap == 18) {
            final (a, b) = lines.joinSegment!;
            expect((a - b).distance, closeTo(gap, 1));
            expect(lines.joinPoint, (a + b) / 2);
            expect(rule?.target, Property.wetFlammable);
            expect(lines.nextStep, DrawingStep.complete);
            expect([drop, fuel].nextStep, DrawingStep.action);
          } else {
            expect(lines.joinPoint, isNull);
            expect(rule, isNull);
            expect(lines.nextStep, DrawingStep.join);
            expect(lines.correction(), contains('Touch'));
          }
        }
      }
    }
  });

  test('enclosing a sign does not count as touching its ink', () {
    final lines = [
      InkStroke(trace(GlyphStroke.liquid)),
      InkStroke([
        for (final point in trace(peaks)) point * .3 + const Offset(90, 100),
      ]),
    ];
    expect(lines.materialSigns, hasLength(2));
    expect(lines.joinSegment, isNull);
    expect(lines.transferSigns, isNull);
  });

  test('crossing between distant samples prevents Transfer', () {
    InkStroke diamond(double x) => InkStroke([
      Offset(x, 50),
      Offset(x + 80, 130),
      Offset(x, 210),
      Offset(x - 80, 130),
      Offset(x, 50),
    ]);
    final lines = [
      diamond(90),
      InkStroke(trace(GlyphStroke.transfer)),
      diamond(190),
    ];
    expect(lines.joinPoint, const Offset(140, 100));
    expect(lines.transferSigns, isNull);
    expect(lines.nextStep, DrawingStep.overlap);
    expect(
      Inscription.fromStrokes([...lines, InkStroke(trace(ring))]).compile(),
      isNull,
    );
  });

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
        GlyphStroke.hot,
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
          trace(
            target == GlyphStroke.liquid
                ? GlyphStroke.nearby
                : GlyphStroke.ahead,
          ),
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
