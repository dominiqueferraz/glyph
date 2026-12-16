import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'glyph.dart' show paperButtonStyle;
import 'shaft.dart';
import 'typography.dart';

class CompletionMark extends StatelessWidget {
  const CompletionMark(this.level, this.record, {super.key, this.size = 20});
  final Level level;
  final StarRecord? record;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        '${record?.count ?? 0} of ${level.starCount} ${level.starCount == 1 ? 'star' : 'stars'}',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final star in RoomStar.values.take(level.starCount))
          Icon(
            (record?.earned(star) ?? false)
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            color: (record?.earned(star) ?? false) ? amber : Colors.white,
            size: size,
            shadows: const [Shadow(blurRadius: 3, color: basalt)],
          ),
      ],
    ),
  );
}

class StarList extends StatelessWidget {
  const StarList(
    this.record,
    this.goals, {
    super.key,
    required this.result,
    required this.level,
  });

  final Level level;
  final StarRecord record;
  final List<StarGoal> goals;
  final bool result;

  static final secondary = GameText.detail.copyWith(
    color: const Color(0xff705447),
  );

  Widget row(int i) {
    final goal = goals[i];
    final earned = record.earned(RoomStar.values[i]);
    final earlier = result && earned && !goal.met;
    final showDetail =
        goal.detail.isNotEmpty &&
        (result || level.collection.isNotEmpty && i > 0);
    final detail = [
      if (earlier) 'Earned earlier',
      if (showDetail) goal.detail,
    ].join(' · ');
    final status = !earned
        ? 'Not earned'
        : earlier
        ? 'Earned earlier'
        : result
        ? 'Earned this run'
        : 'Earned';
    return Semantics(
      container: true,
      excludeSemantics: true,
      label:
          '${goal.title}. $status${showDetail ? '. ${goal.detail.replaceAll('✓', 'reached').replaceAll('○', 'remaining')}' : ''}',
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: goals.length > 1 ? 13 : 9),
        child: Row(
          children: [
            Icon(
              earned ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 30,
              color: earned
                  ? earlier
                        ? const Color(0xffaa722b)
                        : const Color(0xffed8b04)
                  : Colors.white,
              shadows: earned
                  ? null
                  : const [
                      Shadow(color: basalt, blurRadius: 2),
                      Shadow(color: basalt, blurRadius: 2),
                    ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goal.title,
                    style: GameText.label.copyWith(color: basalt),
                  ),
                  if (detail.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(detail, style: secondary),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
    child: Column(
      children: [
        for (final i in Iterable.generate(goals.length)) ...[
          const Divider(height: 1, color: Color(0xffdecbb3)),
          row(i),
        ],
        const Divider(height: 1, color: Color(0xffdecbb3)),
        if (!result && (record.fewest != null || record.mostHeat != null))
          _PersonalBests(record),
      ],
    ),
  );
}

class _PersonalBests extends StatelessWidget {
  const _PersonalBests(this.record);

  final StarRecord record;

  Widget metric(String label, int value) => Semantics(
    container: true,
    excludeSemantics: true,
    label: label,
    value: '$value',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$value', style: GameText.record),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: GameText.caption.copyWith(color: basalt),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 16),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
    decoration: BoxDecoration(
      color: const Color(0xffffe6bf),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              size: 22,
              color: Color(0xff97510d),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Semantics(
                header: true,
                child: Text(
                  'Personal bests',
                  textAlign: TextAlign.center,
                  style: GameText.section,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: 12,
          runSpacing: 12,
          children: [
            if (record.fewest case final fewest?)
              metric('Fewest glyphs', fewest),
            if (record.mostHeat case final heat?)
              metric('Most heat left', heat),
          ],
        ),
      ],
    ),
  );
}

Future<void> showStarGoals(
  BuildContext context,
  Attempt run,
  StarRecord record,
) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    scrollable: true,
    constraints: const BoxConstraints.tightFor(width: 342),
    insetPadding: const EdgeInsets.all(16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
    titlePadding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
    backgroundColor: paper,
    surfaceTintColor: Colors.transparent,
    title: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: levelNumber(run.level.index),
            style: GameText.number.copyWith(color: const Color(0xff97510d)),
          ),
          TextSpan(text: ' · ${run.level.title}', style: GameText.title),
        ],
      ),
      textAlign: TextAlign.center,
    ),
    contentPadding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
    content: StarList(
      record,
      run.starGoals(record),
      level: run.level,
      result: false,
    ),
    actionsAlignment: MainAxisAlignment.center,
    actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        style: paperButtonStyle(primary: true),
        child: const Text('Close'),
      ),
    ],
  ),
);
