import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'inspection_data.dart';
import 'shaft.dart';

export 'inspection_data.dart';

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

const _figures = [FontFeature.tabularFigures()];
const _secondary = Color(0xffd3c6b7);
const _surface = Color(0xff302a2a);
const _line = Color(0xff514743);
const _ink = Color(0xff634f40);
const _tint = Color(0xffefe0cb);

class Inspector extends StatelessWidget {
  const Inspector({
    super.key,
    required this.run,
    required this.selection,
    required this.onSelect,
    required this.onStep,
    required this.pause,
    required this.onClose,
  });
  final Attempt run;
  final Object selection;
  final ValueChanged<Object> onSelect;
  final ValueChanged<bool> onStep;
  final VoidCallback pause, onClose;

  Object get item => trackedItem(selection)!;

  Future<T?> _sheet<T>(BuildContext context, Widget child) {
    pause();
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: paper,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: FractionallySizedBox(
          heightFactor: MediaQuery.viewInsetsOf(context).bottom > 0 ? 1 : .82,
          child: SafeArea(top: false, child: child),
        ),
      ),
    );
  }

  Future<void> choose(BuildContext context) async {
    final next = await _sheet<Object>(
      context,
      _Picker(run: run, selected: item),
    );
    if (next != null && context.mounted) onSelect(next);
  }

  void details(BuildContext context) {
    _sheet<void>(
      context,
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
                      style: const TextStyle(color: _ink, fontSize: 15),
                    ),
                    if (MediaQuery.textScalerOf(context).scale(14) > 19)
                      _Section(title: 'Overview', rows: info.metrics)
                    else ...[
                      const SizedBox(height: 14),
                      _Metrics(info.metrics),
                    ],
                    if (info.details case final more?)
                      for (final group in more().entries)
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
        padding: const EdgeInsets.symmetric(horizontal: 14),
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
                              style: const TextStyle(
                                fontFamily: displayFont,
                                color: paper,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const Icon(Icons.expand_more, size: 21),
                      ],
                    ),
                  ),
                ),
                _Time(run, dark: true),
                IconButton(
                  tooltip: 'Close debug mode',
                  onPressed: onClose,
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: _secondary,
                    size: 21,
                  ),
                ),
              ],
            ),
            Text(
              info.state,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _secondary,
                fontSize: 14,
                height: 1.2,
              ),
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
    if (item is (int, int) ||
        item is HeatSource && run.isCopper(item as HeatSource)) {
      return SizedBox.square(
        dimension: 26,
        child: CustomPaint(painter: Specimen(item is HeatSource ? 'K' : 'Z')),
      );
    }
    if (item case Body b) {
      final tile = run.grid[b.initialRow][b.initialColumn];
      if (materialColors.containsKey(tile)) {
        return SizedBox.square(
          dimension: 26,
          child: CustomPaint(painter: Specimen(tile)),
        );
      }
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
          child: Image.asset(
            'concepts/sprites/png/$sprite.png',
            width: 26,
            height: 26,
            excludeFromSemantics: true,
            cacheWidth: 96,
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
  const _Time(this.run, {this.dark = false});
  final Attempt run;
  final bool dark;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width * .34,
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        'Tick ${run.step ~/ HeatEngine.beat}  ·  ${(run.step * 1000 / HeatEngine.hz).round()} ms',
        style: TextStyle(
          fontFeatures: _figures,
          fontSize: 13,
          color: dark ? _secondary : _ink,
        ),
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
                            style: const TextStyle(
                              color: _secondary,
                              fontSize: 13,
                              height: 1.3,
                            ),
                          ),
                          Text(
                            entry.value,
                            style: TextStyle(
                              color: _valueColor(entry.value, dark: true),
                              fontSize: 19,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                              fontFeatures: _figures,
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
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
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
  const _SheetHeader({required this.title, this.run, this.item});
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
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontFamily: displayFont,
                        color: basalt,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (run != null) _Time(run!),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close_rounded, color: basalt),
              onPressed: () => Navigator.pop(context),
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
      child: Text(
        title,
        style: const TextStyle(
          color: teal,
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      ),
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
                Text(
                  entry.key,
                  style: const TextStyle(color: _ink, fontSize: 15),
                ),
                Text(
                  entry.value,
                  style: TextStyle(
                    color: _valueColor(entry.value),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFeatures: _figures,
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
  const _Picker({required this.run, required this.selected});
  final Attempt run;
  final Object selected;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  final filter = TextEditingController();
  late final run = widget.run;
  late final groups = <String, List<Object>>{
    'Room': [run, run.spell, Landmark.exit, Landmark.stone],
    'Materials': [...run.bodies, ...run.slip.keys],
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
                  style: const TextStyle(color: basalt),
                  cursorColor: teal,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Filter by name',
                    hintStyle: const TextStyle(color: _ink),
                    prefixIcon: const Icon(Icons.search, color: _ink),
                    suffixIcon: filter.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear filter',
                            icon: const Icon(Icons.cancel, color: _ink),
                            onPressed: () => setState(filter.clear),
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
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded, color: basalt),
                  onPressed: () => Navigator.pop(context),
                ),
            ],
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? const Center(
                  child: Text(
                    'No matching objects',
                    style: TextStyle(color: _ink),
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
                          style: TextStyle(
                            color: selected ? teal : basalt,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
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
