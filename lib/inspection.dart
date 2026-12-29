import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'gale_art.dart';
import 'lodestone_art.dart';
import 'glyph.dart' show Mark;
import 'inspection_data.dart';
import 'room_layout.dart';
import 'shaft.dart';
import 'typography.dart';

export 'inspection_data.dart';

part 'cell_properties.dart';

enum Speed {
  quarter(1, '¼×'),
  half(2, '½×'),
  normal(4, '1×'),
  doubleTime(8, '2×'),
  quadruple(16, '4×');

  const Speed(this.quarters, this.label);
  final int quarters;
  final String label;

  Speed get next => values[(index + 1) % values.length];
}

const _secondary = Color(0xffd3c6b7);
const _surface = Color(0xff302a2a);
const _line = Color(0xff514743);
const _ink = Color(0xff634f40);
const _tint = Color(0xffefe0cb);

Future<T?> _inspectionSheet<T>(
  BuildContext context,
  bool glyphsOnLeft,
  Widget child,
) {
  final sidePanel = RoomLayout(MediaQuery.of(Navigator.of(context).context))
      .split;
  return showRoomSheet<T>(
    glyphsOnLeft: glyphsOnLeft,
    context: context,
    useSafeArea: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: MediaQuery.viewInsetsOf(context).bottom > 0
            ? 1
            : sidePanel
            ? 1 - 70 / MediaQuery.sizeOf(context).height
            : .82,
        child: SafeArea(top: false, child: child),
      ),
    ),
  );
}

class Inspector extends StatelessWidget {
  const Inspector({
    super.key,
    required this.run,
    required this.selection,
    required this.glyphsOnLeft,
    required this.onSelect,
    required this.onStep,
    required this.pause,
    required this.onClose,
    this.sidePanel = false,
  });
  final bool glyphsOnLeft;
  final bool sidePanel;
  final Attempt run;
  final Object selection;
  final ValueChanged<Object> onSelect;
  final ValueChanged<bool> onStep;
  final VoidCallback pause, onClose;

  Object get item => trackedItem(selection)!;

  Future<void> choose(BuildContext context) async {
    pause();
    final next = await _inspectionSheet<Object>(
      context,
      glyphsOnLeft,
      _Picker(run: run, selected: item),
    );
    if (next != null && context.mounted) onSelect(next);
  }

  void details(BuildContext context) {
    pause();
    _inspectionSheet<void>(
      context,
      glyphsOnLeft,
      StatefulBuilder(
        builder: (context, refresh) {
          final info = inspectItem(run, item);
          return Column(
            children: [
              _SheetHeader(title: nameOf(run, item), run: run, item: item),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                  children: [
                    Text(
                      info.state,
                      style: GameText.body.copyWith(color: _ink),
                    ),
                    if (MediaQuery.textScalerOf(context).scale(14) > 19)
                      _Section(title: 'Overview', rows: info.metrics)
                    else ...[
                      const SizedBox(height: 14),
                      _Metrics(info.metrics),
                    ],
                    for (final group in [
                      ...?info.details?.call().entries,
                      ...?info.heat?.call().entries,
                    ])
                      _Section(title: group.key, rows: group.value),
                  ],
                ),
              ),
              _Controls(
                onStep: run.outcome == null
                    ? (tick) {
                        onStep(tick);
                        // Leave the room route current for its end-of-run dialog.
                        if (run.outcome != null) {
                          Navigator.pop(context);
                        } else {
                          refresh(() {});
                        }
                      }
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = inspectItem(run, item);
    final name = nameOf(run, item);
    // The full-size, wrapping version of every reading is in Details.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.25,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: sidePanel ? 16 : 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => choose(context),
                    style: TextButton.styleFrom(
                      foregroundColor: amber,
                      minimumSize: const Size(48, 48),
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Symbol(run, item, dark: true),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              name,
                              semanticsLabel: 'Choose object, $name',
                              style: GameText.roomName,
                            ),
                          ),
                        ),
                        const Icon(Icons.expand_more, size: 21),
                      ],
                    ),
                  ),
                ),
                _Time(run.step, dark: true),
                Semantics(
                  label: 'Close debug mode',
                  child: IconButton(
                    onPressed: onClose,
                    alignment: Alignment.centerRight,
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: _secondary,
                      size: 21,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              info.state,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GameText.detail.copyWith(color: _secondary),
            ),
            const SizedBox(height: 9),
            _Metrics(info.metrics),
            _Controls(
              onStep: run.outcome == null ? onStep : null,
              onDetails: () => details(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _Symbol extends StatelessWidget {
  const _Symbol(this.run, this.item, {this.dark = false});
  final Attempt run;
  final Object item;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    if (run.magnet case final field?) {
      if (item is Attempt) {
        return const SizedBox.square(dimension: 26, child: LodestoneNib());
      }
      if (item case (int x, int y) when field.hasPart((x, y))) {
        return SizedBox.square(
          dimension: 26,
          child: CustomPaint(
            painter: MagneticFace(field.tile((x, y)), field.fill((x, y))),
          ),
        );
      }
      if (item case Body b when field.responds(b)) {
        return SizedBox.square(
          dimension: 26,
          child: CustomPaint(
            painter: MagneticFace(field.piece(b), 0, wet: b.boundWater > 0),
          ),
        );
      }
    }
    if (run.level.gale) {
      if (item is Attempt) {
        return const SizedBox.square(dimension: 26, child: GaleNib());
      }
      if (run.gale?.tanks[item] case final tank?) {
        return SizedBox.square(
          dimension: 26,
          child: CustomPaint(painter: TankFace(tank)),
        );
      }
      if (item case Body b
          when run.appearance(b) == Appearance.seed ||
              run.appearance(b) == Appearance.waxedSeed) {
        return SizedBox.square(
          dimension: 26,
          child: CustomPaint(
            painter: SeedFace(
              run.appearance(b) == Appearance.waxedSeed,
              b.boundWater > 0,
            ),
          ),
        );
      }
    }
    if (run.level.spark) {
      if (item is Attempt) {
        return SparkNib(size: 26, charged: run.remaining > 0);
      }
      if (run.circuit!.materialOf(item) != null) {
        return Icon(
          run.hasProperty(item, Property.electrical)
              ? Icons.bolt_rounded
              : Icons.block,
          size: 26,
          color: dark ? paper : basalt,
        );
      }
    }
    if (item is (int, int) ||
        item is HeatSource && run.isCopper(item as HeatSource)) {
      return SizedBox.square(
        dimension: 26,
        child: CustomPaint(painter: Specimen(item is HeatSource ? 'K' : 'Z')),
      );
    }
    if (item case Body b) {
      final tile = run.grid[b.initialRow][b.initialColumn];
      if (run.appearance(b) == Appearance.sponge ||
          run.appearance(b) == Appearance.dripstone) {
        return SizedBox.square(
          dimension: 26,
          child: CustomPaint(
            painter: Specimen.cell(
              run.grid,
              b.initialColumn,
              b.initialRow,
              body: b,
            ),
          ),
        );
      }
      if (materialColors.containsKey(tile) &&
          !b.meltsToWater &&
          b.property != Property.liquid) {
        return SizedBox.square(
          dimension: 26,
          child: CustomPaint(painter: Specimen(tile)),
        );
      }
    }
    if (item is Attempt && run.frost) {
      return SizedBox.square(
        dimension: 26,
        child: FrostNib(charge: run.heat / run.capacity),
      );
    }
    final sprite = switch (item) {
      Attempt() => 'wisp',
      Body body => switch (run.appearance(body)) {
        Appearance.timber => 'wood',
        final appearance => appearance.name,
      },
      HeatSource source => source.isLava ? 'lava' : 'iron',
      Parcel(buoyant: false) || Deposit() => 'ash',
      _ => null,
    };
    if (sprite != null) {
      // The chamber assets sit on the floor. In a standalone icon, centre
      // the visible part of the 256 px sprite, excluding transparent sky.
      final top = switch (sprite) {
        'ash' => 160,
        'moss' => 71,
        _ => 0,
      };
      return ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: FractionalTranslation(
          translation: Offset(0, -top / (2 * 256)),
          child: fittedSprite(
            sprite,
            Image.asset(
              'concepts/sprites/png/$sprite.png',
              width: 26,
              height: 26,
              excludeFromSemantics: true,
              cacheWidth: 96,
            ),
          ),
        ),
      );
    }
    return Icon(
      switch (item) {
        Spell() => Icons.auto_awesome_rounded,
        Landmark.stone => Icons.grid_view_rounded,
        Landmark.exit => Icons.exit_to_app_rounded,
        _ => Icons.air_rounded,
      },
      color: dark ? amber : teal,
      size: 26,
    );
  }
}

class _Time extends StatelessWidget {
  const _Time(this.step, {this.dark = false});
  final int step;
  final bool dark;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width * .34,
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        'Tick ${step ~/ HeatEngine.beat} (${(step * 1000 / HeatEngine.hz).round()} ms)',
        style: GameText.smallReading.copyWith(color: dark ? _secondary : _ink),
      ),
    ),
  );
}

Color _valueColor(String value, {bool dark = false}) {
  if (value.startsWith('+')) return dark ? const Color(0xff94e1d5) : teal;
  if (value.startsWith('−')) return dark ? amber : const Color(0xffad400e);
  return dark ? paper : basalt;
}

class _Metrics extends StatelessWidget {
  const _Metrics(this.metrics);
  final Readings metrics;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            for (final (index, entry) in metrics.entries.indexed) ...[
              if (index != 0)
                const SizedBox(
                  width: 1,
                  height: 32,
                  child: ColoredBox(color: _line),
                ),
              Expanded(
                child: Semantics(
                  label: '${entry.key} ${entry.value}',
                  excludeSemantics: true,
                  child: SizedBox(
                    height: scale.scale(43),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          Text(
                            entry.key,
                            style: GameText.compact.copyWith(color: _secondary),
                          ),
                          Text(
                            entry.value,
                            style: GameText.metric.copyWith(
                              color: _valueColor(entry.value, dark: true),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.onStep, this.onDetails});
  final ValueChanged<bool>? onStep;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context) {
    final sheet = onDetails == null;
    Widget button(
      IconData icon,
      String label,
      VoidCallback? press, {
      bool primary = false,
    }) => Expanded(
      flex: primary ? 6 : 5,
      child: TextButton(
        onPressed: press,
        style: TextButton.styleFrom(
          disabledForegroundColor: sheet ? _ink : _secondary,
          disabledBackgroundColor: sheet ? _tint : _surface,
          foregroundColor: primary
              ? basalt
              : sheet
              ? teal
              : paper,
          backgroundColor: primary
              ? amber
              : sheet
              ? _tint
              : _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19),
              const SizedBox(width: 4),
              Text(label, style: GameText.action),
            ],
          ),
        ),
      ),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.25,
      child: Padding(
        padding: sheet
            ? const EdgeInsets.fromLTRB(18, 8, 18, 4)
            : const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            button(
              Icons.navigate_next_rounded,
              'Step',
              onStep == null ? null : () => onStep!(false),
            ),
            const SizedBox(width: 8),
            button(
              Icons.skip_next_rounded,
              'Next tick',
              onStep == null ? null : () => onStep!(true),
              primary: true,
            ),
            if (onDetails != null) ...[
              const SizedBox(width: 8),
              button(Icons.list_alt_rounded, 'Details', onDetails),
            ],
          ],
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({
    required this.title,
    this.run,
    this.item,
    this.step,
    this.browse,
  });
  final VoidCallback? browse;
  final int? step;
  final String title;
  final Attempt? run;
  final Object? item;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        height: 4,
        width: 36,
        margin: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          color: const Color(0xffd6c4ac),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 6, 4),
        child: Row(
          children: [
            if (item != null) ...[
              _Symbol(run!, item!),
              const SizedBox(width: 9),
            ],
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: GameText.title),
                  ),
                  if (step ?? run?.step case final tick?) _Time(tick),
                ],
              ),
            ),
            if (browse != null)
              Semantics(
                label: 'Browse objects',
                child: IconButton(
                  icon: const Icon(Icons.list_rounded, color: teal),
                  onPressed: browse,
                ),
              ),
            Semantics(
              label: 'Close',
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: basalt),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 15, bottom: 4),
    child: Semantics(
      header: true,
      child: Text(title, style: GameText.section.copyWith(color: teal)),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});
  final String title;
  final Readings rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Heading(title),
      for (final entry in rows.entries) ...[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: MergeSemantics(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 4,
              children: [
                Text(entry.key, style: GameText.body.copyWith(color: _ink)),
                Text(
                  entry.value,
                  style: GameText.reading.copyWith(
                    color: _valueColor(entry.value),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1, color: Color(0xffe6d7c3)),
      ],
    ],
  );
}

class _Picker extends StatefulWidget {
  const _Picker({required this.run, this.selected});
  final Attempt run;
  final Object? selected;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  final filter = TextEditingController();
  late final run = widget.run;
  late final groups = <String, List<Object>>{
    'Room': [run, run.spell, Landmark.exit, Landmark.stone],
    'Materials': [...run.bodies, ...run.slip.keys],
    if (run.circuit case final circuit?) 'Circuit': [...circuit.fixed.keys],
    'Heat sources': [...run.sources],
    'Wet air': [...run.wetAir.keys],
    'Ash piles': [...run.deposits.values],
    'Particles': [...run.particles],
  };

  @override
  void dispose() {
    filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final query = filter.text.trim().toLowerCase();
    final entries = <Object>[];
    for (final group in groups.entries) {
      final matches = group.value
          .where(
            (item) =>
                query.isEmpty ||
                nameOf(run, item).toLowerCase().contains(query),
          )
          .toList();
      if (matches.isNotEmpty) entries.addAll([group.key, ...matches]);
    }
    return Column(
      children: [
        if (!typing) const _SheetHeader(title: 'Inspect object'),
        Padding(
          padding: EdgeInsets.fromLTRB(16, typing ? 18 : 0, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: filter,
                  autocorrect: false,
                  keyboardAppearance: Brightness.light,
                  style: GameText.body.copyWith(color: basalt),
                  cursorColor: teal,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Filter by name',
                    hintStyle: GameText.body.copyWith(color: _ink),
                    prefixIcon: const Icon(Icons.search, color: _ink),
                    suffixIcon: filter.text.isEmpty
                        ? null
                        : Semantics(
                            label: 'Clear filter',
                            child: IconButton(
                              icon: const Icon(Icons.cancel, color: _ink),
                              onPressed: () => setState(filter.clear),
                            ),
                          ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    filled: true,
                    fillColor: _tint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              if (typing)
                Semantics(
                  label: 'Close',
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: basalt),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? Center(
                  child: Text(
                    'No matching objects',
                    style: GameText.body.copyWith(color: _ink),
                  ),
                )
              : ListView.builder(
                  key: ValueKey(query),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final item = entries[index];
                    if (item is String) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: _Heading(item),
                      );
                    }
                    final selected = item == widget.selected;
                    return Material(
                      type: MaterialType.transparency,
                      child: ListTile(
                        minTileHeight: 48,
                        minLeadingWidth: 26,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        selected: selected,
                        selectedTileColor: const Color(0x1f147276),
                        leading: _Symbol(run, item),
                        onTap: () => Navigator.pop(context, item),
                        title: Text(
                          nameOf(run, item),
                          style: selected
                              ? GameText.action.copyWith(color: teal)
                              : GameText.body.copyWith(color: basalt),
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: teal,
                              )
                            : null,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
