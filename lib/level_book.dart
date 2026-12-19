import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'completion_mark.dart';
import 'glyph.dart';
import 'shaft.dart';
import 'typography.dart';

typedef _Group = MapEntry<String, List<int>>;

class LevelBook extends StatelessWidget {
  const LevelBook({
    super.key,
    required this.levels,
    required this.attempts,
    required this.onOpen,
    this.initialLevel,
    this.record,
  });

  final StarRecord? Function(Level)? record;
  final Level? initialLevel;
  final List<Level> levels;
  final Map<Level, Attempt> attempts;
  final Future<void> Function(Level) onOpen;

  static final _groups = <Level, String>{
    for (final form in NibForm.values)
      ..._pages(Level.campaign.where((level) => level.form == form).toList()),
  };

  static Map<Level, String> _pages(List<Level> rooms) {
    final groups = <Level, String>{};
    for (var i = 0; i < rooms.length; i += 10) {
      final page = rooms.skip(i).take(10);
      final title =
          '${page.first.form.title} · ${page.first.numberLabel}–${page.last.numberLabel}';
      for (final level in page) {
        groups[level] = title;
      }
    }
    return groups;
  }

  static String group(Level level) => _groups[level]!;

  // Mixed pages take their name from a featured location. Room subtitles
  // still identify the actual location of each puzzle.
  static String _pageTitle(Level level) => switch ((level.number - 1) ~/ 10) {
    0 => 'The Ember Caves',
    1 => 'The Deepworks',
    2 => 'The Wickworks',
    3 => 'The Thaw',
    4 => 'The Kilns',
    5 => 'The Frozen Coast',
    6 => CoastSetting.tideCaves.title,
    7 => CoastSetting.saltworks.title,
    8 => CoastSetting.glacier.title,
    9 => CoastSetting.divide.title,
    10 => 'The Thunder Reeds',
    11 => 'The Drowned Exchange',
    12 => 'The Glass Desert',
    13 => 'The Copper Orchard',
    14 => 'The Electric Reef',
    _ => location(level),
  };

  static String location(Level level) {
    if (level.index < Level.frozenSill.index) return 'The Ember Caves';
    if (level.index < Level.corkLift.index) return 'The Thaw';
    if (level.index < Level.plug.index) return 'The Deepworks';
    if (level.index < Level.firstDraw.index) return 'The Wickworks';
    if (level.lodestone) {
      return const [
        'The Compass Mines',
        'The Ironwood',
        'Fault Lines',
        'Back through the Mines',
        'The Returning Sea',
      ][(level.number - 201) ~/ 10];
    }
    if (level.index >= Level.rainScreen.index) return 'The Storm Canopy';
    if (level.index >= Level.corkSpire.index) return 'The High Vents';
    if (level.index >= Level.sandLift.index) return 'The Black Dunes';
    if (level.index >= Level.pipeMouth.index) return 'The Organ Cliffs';
    if (level.gale) return 'The Seed Vault';
    if (level.exchange) return 'The Drowned Exchange';
    if (level.desert) return 'The Glass Desert';
    if (level.reef) return 'The Electric Reef';
    if (level.gusts.isNotEmpty) return 'The Thunder Reeds';
    if (level.spark) return 'The Copper Orchard';
    return level.coast?.title ?? 'The Kilns';
  }

  Widget _summary(_Group group, {VoidCallback? onTap}) {
    final title = _pageTitle(levels[group.value.first]);
    final range = group.key;
    var earned = 0;
    var available = 0;
    for (final i in group.value) {
      final level = levels[i];
      earned += record?.call(level)?.count ?? 0;
      available += level.starCount;
    }
    final total = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$earned / $available',
            style: GameText.number.copyWith(color: paper),
          ),
          const SizedBox(width: 6),
          StarIcon(filled: earned == available, size: 24),
        ],
      ),
    );
    return Semantics(
      header: onTap == null,
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      label: '$title, $range, $earned of $available stars',
      child: onTap == null
          ? Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GameText.pageTitle),
                    Text(range, style: GameText.detail.copyWith(color: silver)),
                  ],
                ),
                total,
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GameText.roomName,
                ),
                const SizedBox(height: 2),
                Text(
                  range,
                  textAlign: TextAlign.center,
                  style: GameText.detail.copyWith(color: silver),
                ),
                const SizedBox(height: 8),
                total,
              ],
            ),
    );
  }

  void _browse(BuildContext context, _Group group) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => _LevelsPage(book: this, group: group),
      ),
    );
  }

  Widget _groupBox(BuildContext context, _Group group) {
    void open() => _browse(context, group);
    return Card(
      semanticContainer: false,
      margin: EdgeInsets.zero,
      color: const Color(0xff332926),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xff58453b)),
      ),
      child: InkWell(
        onTap: open,
        child: Container(
          constraints: const BoxConstraints(minHeight: 112),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: _summary(group, onTap: open),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<int>>{};
    for (final (i, level) in levels.indexed) {
      (groups[group(level)] ??= []).add(i);
    }
    final entries = groups.entries.toList();
    final singleColumn = MediaQuery.textScalerOf(context).scale(22) > 30;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < entries.length; i += singleColumn ? 1 : 2) ...[
            if (i > 0) const SizedBox(height: 12),
            if (singleColumn)
              SizedBox(
                width: double.infinity,
                child: _groupBox(context, entries[i]),
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _groupBox(context, entries[i])),
                    const SizedBox(width: 12),
                    if (i + 1 < entries.length)
                      Expanded(child: _groupBox(context, entries[i + 1]))
                    else
                      const Spacer(),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _LevelsPage extends StatefulWidget {
  const _LevelsPage({required this.book, required this.group});
  final LevelBook book;
  final _Group group;

  @override
  State<_LevelsPage> createState() => _LevelsPageState();
}

class _LevelsPageState extends State<_LevelsPage> {
  LevelBook get book => widget.book;
  final target = GlobalKey();
  int? initialIndex;

  @override
  void initState() {
    super.initState();
    if (book.initialLevel != null) {
      initialIndex = book.levels.indexOf(book.initialLevel!);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (target.currentContext case final row?) {
          Scrollable.ensureVisible(row, alignment: .5);
        }
      });
    }
  }

  Future<void> open(int index) async {
    await book.onOpen(book.levels[index]);
    if (mounted) setState(() {});
  }

  Widget room(int index) {
    final level = book.levels[index];
    final attempt = book.attempts[level];
    final resume =
        attempt != null && attempt.step > 0 && attempt.outcome == null;
    final record = book.record?.call(level);
    final location = LevelBook.location(level);
    final label = resume
        ? 'Resume ${level.title}'
        : 'Level ${level.number}, ${level.title}, $location';
    void choose() => open(index);
    return Semantics(
      key: index == initialIndex ? target : null,
      container: true,
      button: true,
      excludeSemantics: true,
      label: record == null ? label : '$label, complete',
      value:
          '${record?.count ?? 0} of ${level.starCount} ${level.starCount == 1 ? 'star' : 'stars'}',
      onTap: choose,
      child: ListTile(
        onTap: choose,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minLeadingWidth: 24,
        horizontalTitleGap: 10,
        leading: Text(level.numberLabel, style: GameText.levelNumber),
        title: Text(level.title, style: GameText.roomName),
        subtitle: Text(
          resume ? 'Resume · $location' : location,
          style: GameText.detail.copyWith(color: silver),
        ),
        trailing: CompletionMark(level, record),
      ),
    );
  }

  Widget rooms() {
    final indices = widget.group.value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        semanticContainer: false,
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        color: const Color(0xff332926),
        elevation: 0,
        child: Column(
          children: [
            for (final (position, index) in indices.indexed) ...[
              if (position > 0)
                const Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: Color(0x26fdf1df),
                ),
              room(index),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final header = Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      ActionButton(
                        'Back',
                        Icons.arrow_back_rounded,
                        () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 6),
                      Expanded(child: book._summary(widget.group)),
                    ],
                  ),
                );
                // Allow the heading to scroll away when large type or a short
                // viewport would leave too little space for a whole room row.
                if (bounds.maxHeight <
                    MediaQuery.textScalerOf(context).scale(22) * 15) {
                  return SingleChildScrollView(
                    child: Column(children: [header, rooms()]),
                  );
                }
                return Column(
                  children: [
                    header,
                    Expanded(child: SingleChildScrollView(child: rooms())),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}
