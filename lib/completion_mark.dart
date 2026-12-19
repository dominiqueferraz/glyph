import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'glyph.dart' show paperButtonStyle, rust;
import 'room_layout.dart';
import 'shaft.dart';
import 'tips.dart';
import 'typography.dart';

class StarIcon extends StatelessWidget {
  const StarIcon({super.key, required this.filled, required this.size});

  // One gold with at least 3:1 contrast on both paper and the dark cards.
  static const gold = Color(0xffc87a00);
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    filled ? Icons.star_rounded : Icons.star_outline_rounded,
    color: gold,
    size: size,
  );
}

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
          StarIcon(filled: record?.earned(star) ?? false, size: size),
      ],
    ),
  );
}

class StarList extends StatelessWidget {
  const StarList(
    this.record,
    this.goals, {
    super.key,
    this.tips,
    required this.result,
    this.coldCapacity,
  });

  final StarRecord? record;
  final List<String>? tips;
  final List<StarGoal> goals;
  final bool result;
  final int? coldCapacity;

  Widget row(int i) {
    final goal = goals[i];
    final star = RoomStar.values[i];
    final earned = record?.earned(star) ?? false;
    final status = earned ? 'Earned' : 'Not earned';
    final title = i == 0 && !earned ? 'Escape' : goal.title;
    if (tips case final hints?) {
      return ExpansionTile(
        initiallyExpanded: hints.length == 1,
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 14),
        expandedAlignment: Alignment.centerLeft,
        shape: const Border(),
        leading: StarIcon(filled: earned, size: 26),
        iconColor: rust,
        collapsedIconColor: basalt,
        title: Text(
          title,
          semanticsLabel: '$title. $status',
          style: GameText.label.copyWith(color: basalt),
        ),
        children: [
          Text(hints[i], style: GameText.body.copyWith(color: basalt)),
        ],
      );
    }
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$title. $status',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            StarIcon(filled: earned, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title, style: GameText.label.copyWith(color: basalt)),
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
        if (!result && tips == null && record != null)
          PersonalBests(record!, coldCapacity: coldCapacity),
      ],
    ),
  );
}

class PersonalBests extends StatelessWidget {
  const PersonalBests(
    this.record, {
    super.key,
    this.previous,
    this.coldCapacity,
  });

  final int? coldCapacity;

  final StarRecord record;
  // On the completion screen, show only records that beat an existing best.
  final StarRecord? previous;

  Widget metric(String label, String shortLabel, int value, int? before) =>
      Semantics(
        container: true,
        excludeSemantics: true,
        label: label,
        value: before == null ? '$value' : '$value, previous best $before',
        child: before != null
            ? Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$shortLabel ',
                      style: GameText.caption.copyWith(color: basalt),
                    ),
                    TextSpan(
                      text: '$before → ',
                      style: GameText.detail.copyWith(
                        color: const Color(0xff705447),
                      ),
                    ),
                    TextSpan(
                      text: '$value',
                      style: GameText.number.copyWith(color: teal),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              )
            : Column(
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
  Widget build(BuildContext context) {
    final old = previous;
    final metrics = <Widget>[
      if (record.fewest case final fewest?)
        if (old == null || old.fewest != null && fewest < old.fewest!)
          metric('Fewest glyphs', 'Glyphs', fewest, old?.fewest),
      if (record.mostHeat case final heat?)
        if (old == null || old.mostHeat != null && heat > old.mostHeat!)
          // The saved maximum heat is exactly the minimum cold remaining.
          if (coldCapacity case final capacity?)
            metric(
              'Least cold left',
              'Cold',
              capacity - heat,
              old?.mostHeat == null ? null : capacity - old!.mostHeat!,
            )
          else
            metric('Most heat left', 'Heat', heat, old?.mostHeat),
    ];
    if (metrics.isEmpty) return const SizedBox.shrink();
    final title = old == null
        ? 'Personal bests'
        : metrics.length == 1
        ? 'New personal best'
        : 'New personal bests';
    return Container(
      margin: old == null
          ? const EdgeInsets.only(top: 16)
          : const EdgeInsets.fromLTRB(8, 10, 8, 0),
      padding: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: old == null ? 14 : 8,
      ),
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
                    title,
                    textAlign: TextAlign.center,
                    style: GameText.section,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: old == null ? 8 : 2),
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            spacing: 12,
            runSpacing: 4,
            children: metrics,
          ),
        ],
      ),
    );
  }
}

Future<void> showStarGoals(
  BuildContext context,
  Attempt run,
  StarRecord? record, {
  bool tips = false,
  required bool glyphsOnLeft,
}) => showDialog<void>(
  context: context,
  useSafeArea: false,
  builder: (context) => RoomDialog(
    glyphsOnLeft: glyphsOnLeft,
    child: AlertDialog(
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
              text: run.level.numberLabel,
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
        run.starGoals(record ?? const StarRecord()),
        tips: tips ? run.level.tips : null,
        result: false,
        coldCapacity: run.frost ? run.capacity : null,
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
  ),
);
