import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'shaft.dart';

class CompletionMark extends StatelessWidget {
  const CompletionMark(
    this.level,
    this.record, {
    super.key,
    this.size = 20,
    this.vertical = false,
  });
  final Level level;
  final StarRecord record;
  final double size;
  final bool vertical;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${record.count} of ${level.starCount} stars',
    excludeSemantics: true,
    child: Flex(
      direction: vertical ? Axis.vertical : Axis.horizontal,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final star in RoomStar.values.take(level.starCount))
          Icon(
            record.earned(star)
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            color: record.earned(star) ? amber : silver,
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

  static const secondary = TextStyle(
    fontSize: 14,
    color: Color(0xff705447),
    height: 1.28,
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
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Icon(
              earned ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 30,
              color: earned
                  ? earlier
                        ? const Color(0xffaa722b)
                        : const Color(0xffed8b04)
                  : const Color(0xff82695a),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goal.title,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: basalt,
                    ),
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
        if (!result && record.fewest != null) ...[
          const SizedBox(height: 12),
          Text(
            'Personal bests',
            style: secondary.copyWith(fontWeight: FontWeight.bold, color: teal),
          ),
          Text(
            '${record.fewest} glyph${record.fewest == 1 ? '' : 's'} · ${record.mostHeat} heat',
            style: secondary,
          ),
        ],
        if (goals.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              result
                  ? 'Stars add up across escapes. Tap the stars above the chamber to review your goals.'
                  : 'Stars add up across escapes. Each filled slot counts once, including Wait and repeats.',
              textAlign: TextAlign.center,
              style: secondary,
            ),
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
    backgroundColor: paper,
    surfaceTintColor: Colors.transparent,
    title: Text(
      '${levelNumber(run.level.index)} · ${run.level.title}',
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: displayFont,
        fontSize: 25,
        fontWeight: FontWeight.bold,
        color: basalt,
      ),
    ),
    contentPadding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
    content: StarList(
      record,
      run.starGoals(record),
      level: run.level,
      result: false,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close', style: TextStyle(color: teal)),
      ),
    ],
  ),
);
