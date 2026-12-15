import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'completion_mark.dart';
import 'glyph.dart';
import 'shaft.dart';

part 'level_index.dart';
part 'level_preview.dart';

String _number(int index) => (index + 1).toString().padLeft(2, '0');

class LevelBook extends StatefulWidget {
  const LevelBook({
    super.key,
    required this.levels,
    required this.attempts,
    required this.onOpen,
    required this.onSettings,
    this.initialLevel,
    this.records = const {},
  });

  final Map<Level, StarRecord> records;
  final Level? initialLevel;
  final List<Level> levels;
  final Map<Level, Attempt> attempts;
  final ValueChanged<Level> onOpen;
  final VoidCallback onSettings;

  @override
  State<LevelBook> createState() => _LevelBookState();
}

class _LevelBookState extends State<LevelBook> {
  static const pageSize = 4;
  late int page = widget.initialLevel == null
      ? 0
      : widget.levels.indexOf(widget.initialLevel!) ~/ pageSize;
  double drag = 0;
  int get pages => (widget.levels.length / pageSize).ceil();

  String range(int page) {
    final start = page * pageSize;
    final end = math.min(start + pageSize, widget.levels.length) - 1;
    return start == end ? _number(start) : '${_number(start)}–${_number(end)}';
  }

  void go(int target) {
    if (target >= 0 && target < pages) setState(() => page = target);
  }

  Future<void> browse() async {
    final index = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _LevelIndex(widget.levels, widget.attempts, widget.records),
      ),
    );
    if (!mounted || index == null) return;
    go(index ~/ pageSize);
    widget.onOpen(widget.levels[index]);
  }

  Widget header() => Row(
    children: [
      if (pages == 1) ...[
        const Text(
          'LEVELS',
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 3,
            fontWeight: FontWeight.w700,
            color: Color(0xffe3cdb0),
          ),
        ),
        const Expanded(
          child: Divider(indent: 12, endIndent: 8, color: Color(0x66e3cdb0)),
        ),
      ] else ...[
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: browse,
              style: TextButton.styleFrom(
                foregroundColor: amber,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(48, 48),
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.manage_search_rounded, size: 24),
                    SizedBox(width: 5),
                    Text(
                      'All levels',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        ActionButton(
          'Previous levels',
          Icons.chevron_left_rounded,
          page == 0 ? null : () => go(page - 1),
        ),
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                range(page),
                style: const TextStyle(
                  color: paper,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        ActionButton(
          'Next levels',
          Icons.chevron_right_rounded,
          page + 1 == pages ? null : () => go(page + 1),
        ),
      ],
      ActionButton('Settings', Icons.settings_outlined, widget.onSettings),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final first = page * pageSize;
    return LayoutBuilder(
      builder: (context, box) {
        final single =
            MediaQuery.textScalerOf(context).scale(22) > 29 ||
            box.maxWidth < 280;
        final width = single ? box.maxWidth : (box.maxWidth - 16) / 2;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 4),
            header(),
            const SizedBox(height: 6),
            Flexible(
              child: GestureDetector(
                excludeFromSemantics: true,
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: pages == 1 ? null : (_) => drag = 0,
                onHorizontalDragUpdate: pages == 1
                    ? null
                    : (details) => drag += details.delta.dx,
                onHorizontalDragEnd: pages == 1
                    ? null
                    : (details) {
                        final speed = details.primaryVelocity ?? 0;
                        if (drag.abs() > 48 || speed.abs() > 300) {
                          go(
                            page -
                                (drag.abs() > 48 ? drag : speed).sign.toInt(),
                          );
                        }
                      },
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: box.maxWidth,
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 14,
                      children: [
                        for (
                          int i = first;
                          i < math.min(first + pageSize, widget.levels.length);
                          i++
                        )
                          SizedBox(
                            width: width,
                            child: tile(i, widget.levels[i], single),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget tile(int index, Level level, bool single) {
    final attempt = widget.attempts[level];
    final resume =
        attempt != null && attempt.step > 0 && attempt.outcome == null;
    final record = widget.records[level];
    final complete = record != null;
    void open() => widget.onOpen(level);
    final preview = AspectRatio(
      aspectRatio: 1.55,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _Miniature(level),
            Positioned(
              left: 10,
              top: 20,
              bottom: 0,
              child: Center(
                child: Text(
                  _number(index),
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    color: amber,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 7,
              top: 20,
              bottom: 0,
              child: Center(
                child: complete
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        child: CompletionMark(
                          level,
                          record,
                          size: 19,
                          vertical: true,
                        ),
                      )
                    : Icon(
                        Icons.play_arrow_rounded,
                        color: resume ? silver : amber,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
    final caption = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          level.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            height: 1.15,
            color: paper,
          ),
        ),
        if (resume) const Text('Resume', style: TextStyle(color: silver)),
      ],
    );
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      onTap: open,
      value: complete ? '${record.count} of ${level.starCount} stars' : null,
      label: resume
          ? 'Resume ${level.title}${complete ? ', complete' : ''}'
          : 'Level ${index + 1}, ${level.title}${complete ? ', complete' : ''}',
      child: InkWell(
        onTap: open,
        borderRadius: BorderRadius.circular(12),
        child: single
            ? Row(
                children: [
                  Flexible(flex: 1, child: preview),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: caption,
                    ),
                  ),
                ],
              )
            : Column(children: [preview, const SizedBox(height: 3), caption]),
      ),
    );
  }
}
