part of 'inspection.dart';

/// Read even the lazy detail rows at pointer down, before another physics step.
class CellSnapshot {
  CellSnapshot.capture(Attempt run, Object item)
    : name = nameOf(run, item),
      step = run.step {
    final info = inspectItem(run, item, allProperties: true);
    states = info.states;
    liquid = run.containedLiquid(item)?.name;
    metrics = info.metrics;
    details = info.details?.call() ?? const {};
    heat = info.heat?.call() ?? const {};
  }

  final String name;
  final int step;
  late final List<String> states;
  late final String? liquid;
  late final Readings metrics;
  late final Map<String, Readings> details, heat;
}

Future<void> showCellProperties(
  BuildContext context,
  CellSnapshot cell, {
  Attempt? run,
  bool glyphsOnLeft = false,
}) async {
  await showRoomSheet<void>(
    glyphsOnLeft: glyphsOnLeft,
    context: context,
    useSafeArea: true,
    barrierColor: const Color(0x70201a19),
    builder: (context) => StatefulBuilder(
      builder: (context, refresh) {
        Future<void> browse() async {
          final next = await _inspectionSheet<Object>(
            context,
            glyphsOnLeft,
            _Picker(run: run!),
          );
          if (next != null && context.mounted) {
            refresh(() => cell = CellSnapshot.capture(run, next));
          }
        }

        final large = MediaQuery.textScalerOf(context).scale(14) > 19;
        final pages = {
          'Properties': _Properties(cell, large: large),
          if (cell.details.isNotEmpty) 'Details': _Groups(cell.details),
          if (cell.heat.isNotEmpty) 'Heat': _Groups(cell.heat),
        };
        return SafeArea(
          top: false,
          child: DefaultTabController(
            key: ObjectKey(cell),
            length: pages.length,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.sizeOf(context).height * (large ? .82 : .46),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SheetHeader(
                    title: cell.name,
                    step: cell.step,
                    browse: run == null ? null : browse,
                  ),
                  if (pages.length == 1)
                    Flexible(child: pages.values.single)
                  else ...[
                    TabBar(
                      isScrollable: large,
                      tabAlignment: large
                          ? TabAlignment.start
                          : TabAlignment.fill,
                      labelPadding: EdgeInsets.symmetric(
                        horizontal: large ? 12 : 4,
                      ),
                      indicatorColor: teal,
                      dividerColor: const Color(0xffdfcdb6),
                      labelColor: teal,
                      unselectedLabelColor: _ink,
                      labelStyle: GameText.label,
                      tabs: [for (final label in pages.keys) Tab(text: label)],
                    ),
                    Expanded(
                      child: TabBarView(children: pages.values.toList()),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _Properties extends StatelessWidget {
  const _Properties(this.cell, {required this.large});
  final CellSnapshot cell;
  final bool large;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final state in cell.states) _Trait(state)],
        ),
        if (cell.liquid case final liquid?) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Contains $liquid',
                style: GameText.label.copyWith(color: _ink),
              ),
              _Trait(Property.loose.label),
              _Trait(Property.liquid.label),
            ],
          ),
        ],
        if (large)
          _Section(title: 'Overview', rows: cell.metrics)
        else ...[
          const SizedBox(height: 18),
          if (cell.metrics.length <= 3)
            _Metrics(cell.metrics)
          else ...[
            _Metrics(Map.fromEntries(cell.metrics.entries.take(3))),
            const SizedBox(height: 6),
            _Metrics(Map.fromEntries(cell.metrics.entries.skip(3))),
          ],
        ],
      ],
    ),
  );
}

class _Groups extends StatelessWidget {
  const _Groups(this.groups);
  final Map<String, Readings> groups;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: Column(
      children: [
        for (final group in groups.entries)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            decoration: BoxDecoration(
              color: const Color(0xfffff9ef),
              border: Border.all(color: const Color(0xffe5d2b7)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: _Section(title: group.key, rows: group.value),
          ),
      ],
    ),
  );
}

class _Trait extends StatelessWidget {
  const _Trait(this.label);
  final String label;

  static final signs = {
    for (final property in [
      ...Property.heatTargets,
      Property.heavy,
      Property.loose,
      ...Property.stores,
      ...Property.capacitors,
      Property.wetFlammable,
      Property.looseElectrical,
      Property.looseWet,
    ])
      property.label: property,
  };

  @override
  Widget build(BuildContext context) {
    final ink = switch (label) {
      'Flammable' ||
      'Burning' ||
      'Hot' ||
      'Conductive' => const Color(0xff9c4118),
      'Meltable' ||
      'Partly frozen' ||
      'Freezing' ||
      'Wet' ||
      'Liquid' ||
      'Retains liquid' ||
      'Saturated' ||
      'Spillable' ||
      'Flowing' ||
      'Capillary' ||
      'Porous' ||
      'Absorbent' ||
      'Rising' => teal,
      _ => _ink,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (signs[label] case final property?) ...[
            Mark(Spell.ahead, layer: 1, slot: property, size: 20, ink: ink),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(label, style: GameText.caption.copyWith(color: ink)),
          ),
        ],
      ),
    );
  }
}
