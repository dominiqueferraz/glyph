import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show LongPressGestureRecognizer;
import 'package:material_ui/material_ui.dart' hide Flow;

import 'cavern.dart';
import 'gale_art.dart';
import 'lodestone_art.dart';
import 'completion_mark.dart' show StarIcon;
import 'glyph.dart' show ControlBand, Etching;
import 'shaft.dart';
import 'phase_painter.dart';
import 'inspection.dart';
import 'tutorial.dart';

part 'spark_painter.dart';
part 'fixture_painter.dart';

// Interpolate only between confirmed poses. In particular, quarter speed
// should stay smooth on a high refresh display without predicting a contact.
// Use the batch ID for a stable phase, even as other particles disappear.
// Painting, inspection and the selection ring share the same small drift.
Offset _parcel(ChamberView v, Parcel p, double t) {
  final x = lerpDouble(p.previousX, p.x, t)!;
  final y = lerpDouble(p.previousY, p.y, t)!;
  final phase = p.id * 2.3999632297; // Golden angle.
  final sway = p.buoyant ? .105 : .035;
  return v.position(
    x + sway * math.sin(phase + y * (p.buoyant ? 3 : 7)),
    y + sway * .6 * math.cos(phase * 3 + y * 4),
  );
}

typedef _Afterglow = ({int beat, double x, double y, double power});

// Sprites, selection frames and pulses must agree between simulation steps.
extension on ChamberView {
  Offset centreOf(ThermalCell cell, double blend) =>
      position(cell.leftAt(blend) + cell.width / 2, cell.topAt(blend) + .5);
}

extension on Attempt {
  int visibleActivity(ThermalCell cell) =>
      visibleCasts.fold(0, (sum, cast) => sum + cast.delta(cell).abs());
}

// Both groups share the header rule as their vertical reference. Their
// hit targets extend beyond the visible pills, clear of the Back button.
abstract final class RoomControls {
  static const gap = 10.0;
  static const inkInset = 4.5;
  static const top =
      ControlBand.headerHeight - Etching.ruleInset + gap - inkInset;
  static const meterWidth = 48.0;
  static const reserveWidth = 88.0;
  static const meterHeight = 52.0;
  static const starHeight = 48.0;
  static double starWidth(Level level) =>
      level.starCount == 1 ? 48.0 : 19.0 + 21 * level.starCount;

  // The glacier extends under the divider. Flame's board starts below
  // the decorative paper edge. Convert both targets to board coordinates.
  static ({Rect meters, Rect stars}) bounds(
    Size size,
    Level level,
    EdgeInsets safe,
  ) {
    final y =
        top -
        ControlBand.headerHeight +
        (level.frost ? Chamber.controlOverlap : -Etching.paperEdge);
    final width = starWidth(level);
    return (
      meters: Rect.fromLTWH(
        safe.left + gap,
        y,
        reserveWidth + 2 * meterWidth,
        meterHeight,
      ),
      stars: Rect.fromLTWH(
        size.width - safe.right - gap - width,
        y,
        width,
        starHeight,
      ),
    );
  }
}

class Chamber extends StatefulWidget {
  const Chamber({
    super.key,
    required this.attempt,
    this.highlight = 0,
    this.scenery = EdgeInsets.zero,
    required this.frame,
    required this.blend,
    required this.finishing,
    required this.showLines,
    required this.onSelect,
    this.onInspect,
    this.selected,
    this.ending = kAlwaysCompleteAnimation,
    this.editing = false,
    this.boardInsets,
    this.showStarTarget = false,
    this.onPassage,
  });
  final Attempt attempt;
  final EdgeInsets scenery;
  final double highlight;
  final double frame, blend;
  static const flightSeconds = 1.05;
  final Animation<double> ending;
  final bool finishing, showLines;
  bool get showTargets => showLines && !editing && highlight > 0;
  final Object? selected;
  final ValueChanged<Object> onSelect;
  final ValueChanged<CellSnapshot>? onInspect;
  final bool editing;
  final EdgeInsets? boardInsets;

  ChamberView view(Size size, EdgeInsets safe, {Cavern? cave}) {
    final level = attempt.level;
    final insets = boardInsets;
    if (attempt.plan case CampaignRoom room
        when insets != null && room.passages.isNotEmpty) {
      return ChamberView.opening(
        insets.deflateSize(size),
        room,
      ).shifted(insets.topLeft);
    }
    if (insets == null) {
      return viewFor(
        size,
        attempt.plan,
        cave ?? Cavern.forLevel(attempt.plan),
        safe: safe,
      );
    }
    return ChamberView(
      insets.deflateSize(size),
      attempt.grid,
      frost: level.frost,
      separateControls: true,
    ).shifted(insets.topLeft);
  }

  final bool showStarTarget;
  final ValueChanged<CubePassage>? onPassage;

  static const controlOverlap = 10.0;
  static ChamberView baseView(Size size, RoomPlan plan) => ChamberView(
    size,
    plan.grid,
    verticalInset: plan.profile.frost ? controlOverlap : 0,
    frost: plan.profile.frost,
    reservePrompt: plan.profile.frost && plan.profile.materialLesson != null,
  );

  // Reserve both corners even before the first escape and while editing.
  static ChamberView viewFor(
    Size size,
    RoomPlan plan,
    Cavern cave, {
    EdgeInsets safe = EdgeInsets.zero,
  }) {
    if (plan is CampaignRoom && plan.passages.isNotEmpty) {
      return ChamberView.opening(
        size,
        plan,
        meterHeight: RoomControls.bounds(
          size,
          plan.profile,
          safe,
        ).meters.bottom,
      );
    }
    final controls = RoomControls.bounds(size, plan.profile, safe);
    return baseView(size, plan).clearControls(
      size,
      cave,
      controls.meters.inflate(3),
      controls.stars.inflate(3),
      bottomInset: plan.profile.frost ? 16 : 10,
    );
  }

  @override
  State<Chamber> createState() => _ChamberState();
}

class _ChamberState extends State<Chamber> with SingleTickerProviderStateMixin {
  AnimationController? wind;
  Attempt? preview;

  void previewWind() {
    final still = Attempt(a.plan, []);
    final controller = wind ??=
        AnimationController(
          vsync: this,
          duration: const Duration(
            milliseconds: 1000 * Gust.period * HeatEngine.beat ~/ HeatEngine.hz,
          ),
        )..addListener(() {
          final state = preview;
          if (state == null) return;
          setState(() {
            state.step = (wind!.value * Gust.period * HeatEngine.beat).floor();
            if (wind!.isCompleted) preview = null;
          });
        });
    setState(() => preview = still);
    controller.forward(from: 0);
  }

  bool canPreview(Object item) =>
      a.step == 0 &&
      widget.selected == null &&
      !widget.editing &&
      a.circuit?.sockets.containsKey(item) == true;

  MaterialShaders? shaders;
  @override
  void initState() {
    super.initState();
    if (needsShaders) loadShaders();
  }

  bool get needsShaders => a.panes.isNotEmpty || a.waters.isNotEmpty;

  Future<void> loadShaders() async {
    final loaded = await MaterialShaders.load();
    if (!mounted) {
      loaded.dispose();
      return;
    }
    setState(() => shaders = loaded);
  }

  @override
  void dispose() {
    wind?.dispose();
    hold.dispose();
    shaders?.dispose();
    super.dispose();
  }

  final _glows = <_Afterglow>[];
  int? _lastCast;
  (int, int)? _glowOrigin;

  // Only retain the light, never the selection or a reference to a live
  // cell. At 4× a new cast arrives after just 50 ms of screen time.
  void recordCast() {
    final step = a.step - a.step % HeatEngine.beat;
    final origin = (a.x.floor(), a.y.floor());
    if (_glowOrigin != origin) {
      _glows.clear();
      _glowOrigin = origin;
    }
    _glows.removeWhere((g) => step - g.beat >= 3 * HeatEngine.beat);
    if (!widget.showLines || widget.editing || a.outcome != null) {
      _glows.clear();
      return;
    }
    if (a.casts.isEmpty || _lastCast == step) return;
    _lastCast = step;
    for (final cast in a.visibleCasts) {
      for (final entry in cast.transfers.entries) {
        final cell = entry.key;
        final toNib = cast.rule.action == HeatAction.take;
        final surface = cell is Body && cell.property == Property.liquid
            ? cell.gap
            : cell is HeatSource
            ? 0.0
            : .85;
        _glows.add((
          beat: step,
          x: toNib ? a.x : cell.leftAt(1) + cell.width / 2,
          y: toNib
              ? a.y
              : cast.rule.aimedTransfer
              ? cell.top + .5
              : cell.top + surface,
          power: _power(entry.value),
        ));
      }
    }
  }

  late Cavern cave = Cavern.forLevel(a.plan);
  SeedChannel? channel;
  Attempt get a => widget.attempt;
  // Use every display frame to animate the last settled transaction.
  // The solver and debug inspector always see the full debit and credit.
  double get phase => a.outcome != null && !widget.finishing
      ? 1
      : ((a.step % HeatEngine.beat + widget.frame) / HeatEngine.beat).clamp(
          0.0,
          1.0,
        );
  double get x => lerpDouble(a.previousX, a.x, widget.blend)!;
  double get y => lerpDouble(a.previousY, a.y, widget.blend)!;

  // The core backs away from a shutter to cast. Keep the larger artwork
  // centred against the opposite wall without snapping travel to the grid.
  Offset sparkCentre(ChamberView view, double x, double y) {
    final col = x.floor(), row = y.floor();
    final walls = a.circuit!.fixed;
    final dx = x < col + .5 ? -1 : 1;
    final dy = y < row + .5 ? -1 : 1;
    return view.position(
      walls.containsKey((col + dx, row)) ? col + .5 : x,
      walls.containsKey((col, row + dy)) ? row + .5 : y,
    );
  }

  double get sample => motionStep(a, widget.blend);
  Offset cellCentre(ChamberView view, ThermalCell cell) =>
      view.centreOf(cell, widget.blend);
  double get shownHeat => a.heat + a.tickCost * (1 - phase) / quanta;

  @override
  void didUpdateWidget(Chamber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (preview != null &&
        (a != oldWidget.attempt ||
            a.step != 0 ||
            widget.editing ||
            widget.selected != null)) {
      wind!.stop();
      preview = null;
    }
    if (a != oldWidget.attempt || widget.editing != oldWidget.editing) {
      pending = null;
    }
    if (a != oldWidget.attempt) {
      channel = null;
      _glows.clear();
      _lastCast = null;
    }
    recordCast();
    if (a.plan != oldWidget.attempt.plan) {
      cave = Cavern.forLevel(a.plan);
      channel = null;
      if (needsShaders && shaders == null) loadShaders();
    }
  }

  // The chamber owns the gesture. The touched widget can move, melt or
  // disappear entirely before the long press wins against a debug tap.
  CellSnapshot? pending;
  late LongPressGestureRecognizer hold = newHold();

  LongPressGestureRecognizer newHold() =>
      LongPressGestureRecognizer(debugOwner: this)
        ..onLongPressCancel = () {
          pending = null;
        }
        ..onLongPress = () {
          final cell = pending;
          pending = null;
          // The modal sheet can intercept the release of this pointer.
          // Finish tracking now so the next cell can be inspected immediately.
          hold.dispose();
          hold = newHold();
          if (cell != null) widget.onInspect?.call(cell);
        };

  CellSnapshot snapshot(Object item) =>
      CellSnapshot.capture(item is (int, int) ? preview ?? a : a, item);

  void touch(PointerDownEvent event, Object? item) {
    if (item == null || widget.onInspect == null) return;
    hold.gestureSettings = MediaQuery.gestureSettingsOf(context);
    hold.addPointer(event);
    if (hold.primaryPointer == event.pointer) {
      pending = snapshot(item);
    }
  }

  Object? backgroundAt(
    ChamberView view,
    Offset point, {
    bool debugTap = false,
  }) {
    final cell = (point - view.position(0, 0)) / view.cell;
    final col = cell.dx.floor(), row = cell.dy.floor();
    final inside =
        row >= 0 &&
        row < a.grid.length &&
        col >= 0 &&
        col < a.grid.first.length;
    // Debug taps can also select the decorative rock around Flame rooms.
    if (inside && a.magnet?.hasPart((col, row)) == true) return (col, row);
    if (a.gale?.tanks.containsKey((col, row)) == true) return (col, row);
    if (a.level.spark) {
      if (!inside) return null;
      if (a.walls[row][col]) return (col, row);
    }
    if (!inside && (!debugTap || a.frost)) return null;
    if (cave.rock.contains((point - view.at(0, 0)) / view.scale)) {
      return debugTap ? Landmark.stone : (col, row);
    }
    return a.openAir(col, row) ? (column: col, row: row) : null;
  }

  bool get canSelect =>
      widget.selected != null && !widget.editing && widget.ending.isCompleted;

  Widget object(
    Offset centre,
    double size,
    Object item,
    Widget child,
  ) => Positioned.fromRect(
    // Keep the sprite's animation alive when pickup removes a stack sibling.
    key: item is Attempt ? ObjectKey(item) : null,
    rect: Rect.fromCenter(center: centre, width: size, height: size),
    child: Semantics(
      label: nameOf(a, item),
      value:
          widget.showLines &&
              !widget.editing &&
              phase < 1 &&
              item is ThermalCell
          ? heatRole(item)
          : null,
      button: canSelect || canPreview(item),
      hint: canPreview(item) ? 'Preview gusts' : null,
      onLongPress: widget.onInspect == null
          ? null
          : () => widget.onInspect!(snapshot(item)),
      child: Listener(
        onPointerDown: (event) => touch(event, item),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: canPreview(item)
              ? previewWind
              : !canSelect
              ? null
              : () => widget.onSelect(item),
          child: ExcludeSemantics(child: child),
        ),
      ),
    ),
  );

  String? heatRole(ThermalCell cell) {
    final activity = a.visibleActivity(cell);
    if (activity == 0) return null;
    final delta = a.visibleCasts.fold<int>(
      0,
      (sum, cast) => sum + cast.delta(cell),
    );
    if (delta.abs() < activity) return 'Receiving and supplying heat';
    return delta < 0 ? 'Supplying heat' : 'Receiving heat';
  }

  BoxDecoration matchGlow(ThermalCell cell) {
    // Bring the target up over the first few frames instead of snapping
    // from the gap between casts to a full-strength border.
    final onset = animateMaterials ? (phase * 5).clamp(0.0, 1.0) : 1.0;
    final strength = onset * widget.highlight * _power(a.visibleActivity(cell));
    return BoxDecoration(
      color: amber.withValues(alpha: .08 * strength),
      borderRadius: BorderRadius.circular(5),
      border: Border.all(
        width: 2,
        color: const Color(0xfffffae0).withValues(alpha: .75 * strength),
      ),
      boxShadow: [
        BoxShadow(
          color: amber.withValues(alpha: .26 * strength),
          blurRadius: 8,
        ),
      ],
    );
  }

  Widget block(ChamberView view, Body b) {
    final material = a.appearance(b);
    if (material == Appearance.seed || material == Appearance.waxedSeed) {
      return object(
        cellCentre(view, b),
        view.cell,
        b,
        CustomPaint(
          painter: a.level.lodestone
              ? MagneticFace(a.magnet!.piece(b), 0, wet: b.boundWater > 0)
              : SeedFace(material == Appearance.waxedSeed, b.boundWater > 0),
        ),
      );
    }
    final art = spriteRoot(
      a.grid[b.initialRow][b.initialColumn],
      b.initialColumn,
      b.initialRow,
    );
    final tile = a.grid[b.initialRow][b.initialColumn];
    final active = !widget.editing && a.visibleActivity(b) != 0 && phase < 1;
    if (materialColors.containsKey(tile) && material != Appearance.ice) {
      return object(
        cellCentre(view, b),
        view.cell,
        b,
        Container(
          foregroundDecoration: active && widget.showTargets
              ? matchGlow(b)
              : null,
          child: CustomPaint(
            painter: Specimen.cell(
              a.grid,
              b.initialColumn,
              b.initialRow,
              body: b,
              connections: b.capillary ? a.wickConnections(b) : null,
              sample: animateMaterials ? sample : null,
              phase: phase,
            ),
          ),
        ),
      );
    }
    final spriteName = material == Appearance.timber ? 'wood' : material.name;
    Widget draw(Widget sprite) => material == Appearance.rope
        ? ropeCell(
            a.grid,
            b.column,
            b.initialRow,
            sprite,
            connected: (x, y) => a.bodies.any(
              (other) =>
                  other.solid &&
                  other.column == x &&
                  other.initialRow == y &&
                  (other.top - b.top - (y - b.initialRow)).abs() < 1e-8,
            ),
          )
        : fittedSprite(spriteName, sprite);
    final warmth = b.receivedAt(phase) / b.heatLimit;
    final moisture = animateMaterials ? b.quantityAt(sample) : b.boundWater;
    return object(
      cellCentre(view, b),
      view.cell + .25,
      b,
      Stack(
        fit: StackFit.expand,
        children: [
          if (b.sea && material == Appearance.ice) ...[
            if (warmth > 0)
              Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  widthFactor: 1,
                  heightFactor: b.frozenBed ? b.iceDepth : 1,
                  child: CustomPaint(
                    painter: IceFracture(b.column, b.row, warmth),
                  ),
                ),
              ),
          ] else if (b.frozenBed)
            iceLayer(b, warmth, animateMaterials ? sample / HeatEngine.hz : 0)
          else if (material == Appearance.ice)
            CustomPaint(
              painter: IcePainter(
                warmth,
                outline: cave.iceOutline(b.column, b.row),
                time: animateMaterials
                    ? motionStep(a, widget.blend) / HeatEngine.hz
                    : 0,
              ),
            )
          else if (!b.lit || active)
            draw(
              Image.asset(
                material == Appearance.moss
                    ? '$art/states/png/moss-dry.png'
                    : '$art/png/$spriteName.png',
                color: Color.lerp(
                  Colors.transparent,
                  const Color(0xff97300a),
                  warmth,
                ),
                colorBlendMode: BlendMode.srcATop,
              ),
            ),
          if (material == Appearance.moss && moisture > 0)
            Opacity(
              opacity: math.sqrt((moisture / b.poreCapacity).clamp(0.0, 1.0)),
              child: Image.asset('$art/png/moss.png'),
            ),
          if (b.lit)
            Opacity(
              opacity: math.sqrt(b.fraction) * (active ? phase : 1.0),
              child: draw(
                Image.asset('$art/states/png/$spriteName-burning.png'),
              ),
            ),
          if (active && widget.showTargets)
            DecoratedBox(decoration: matchGlow(b)),
        ],
      ),
    );
  }

  // Geometry and selection are independent. The sheet can be seamless
  // while each square keeps its own heat, glyph target and inspector.
  Map<(int, int), double> iceDepths() {
    final depths = <(int, int), double>{};
    final motion = animateMaterials;
    for (final b in a.bodies) {
      if (!b.sea || b.detached) continue;
      double depth = motion ? b.iceAt(phase) : b.iceDepth;
      if (b.solid && b.meltsToWater && !b.frozenBed) {
        depth = 1;
      } else if (motion && b.thaw != null) {
        depth = 1 - IcePainter.waterDepth(thawAge(b.thaw!.step), 0, 1);
      }
      if (depth > 0) depths[(b.column, b.row)] = depth;
    }
    return depths;
  }

  Widget iceLayer(Body b, double warmth, double time) {
    final depth = animateMaterials ? b.iceAt(phase) : b.iceDepth;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (b.frozenBed && depth < b.iceDepth)
          CustomPaint(
            painter: PoolPainter(b.iceDepth, time, 0, const [], b.column),
          ),
        Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            widthFactor: 1,
            heightFactor: depth,
            child: CustomPaint(
              painter: IcePainter(
                warmth,
                time: time,
                outline: cave.iceOutline(b.column, b.row),
              ),
            ),
          ),
        ),
      ],
    );
  }

  double thawAge(int step) =>
      (motionStep(a, widget.blend) - step) / HeatEngine.hz;

  bool get animateMaterials =>
      !MediaQuery.disableAnimationsOf(context) &&
      (a.outcome == null || widget.ending.isAnimating);

  PoolPainter poolPainter(Body pool) {
    final time = motionStep(a, widget.blend) / HeatEngine.hz;
    final hits = a.impacts
        .where((hit) => pool.basin.contains(hit.pool))
        .toList();
    // Let the displaced surface settle over a few frames after each return.
    final settling = hits.fold<double>(0, (sum, hit) {
      final age = time - hit.step / HeatEngine.hz;
      return sum + hit.volume * math.pow((1 - age * 6).clamp(0.0, 1.0), 2);
    });
    final gap = pool.surfaceGap(phase: phase);
    var depth = (1 - gap - settling / pool.basinWidth).clamp(0.0, 1.0);
    // Displacement lifts a connected water surface, but cannot create one
    // in a dry bed reserved for a loose block. Keep the bed for refill.
    if (pool.sea &&
        pool.displaced > 0 &&
        pool.liquidUnits == 0 &&
        !pool.basin.any((cell) => cell.liquidUnits > 0)) {
      depth = 0;
    }
    if (animateMaterials && !pool.sea) {
      for (final cell in pool.basin) {
        final thaw = cell.thaw;
        if (thaw == null) continue;
        final age = thawAge(thaw.step);
        if (age >= IcePainter.duration) continue;
        depth = IcePainter.waterDepth(age, thaw.depths[pool] ?? 0, depth);
        break;
      }
    }
    final boiling = phase < 1
        ? math.sqrt(
            (pool.evaporatedThisBeat / HeatEngine.maxPulse).clamp(0.0, 1.0),
          )
        : 0.0;
    // Reduce Motion stills the waves and bubbles. The level still changes.
    return MediaQuery.disableAnimationsOf(context)
        ? PoolPainter(depth, 0, boiling, const [], pool.column)
        : PoolPainter(depth, time, boiling, hits, pool.column);
  }

  Iterable<Widget> siphonObjects(
    ChamberView v,
    Attempt room,
    Map<Body, PoolPainter> waters,
    bool motion, {
    List<(Offset, double)> lava = const [],
  }) sync* {
    final size = v.cell;
    final time = motion ? motionStep(a, widget.blend) / HeatEngine.hz : 0.0;
    for (final source in room.sources) {
      final art = spriteRoot(
        source.isLava ? 'L' : room.grid[source.initialRow][source.column],
        source.column,
        source.initialRow,
      );
      final active = a.visibleActivity(source) != 0 && phase < 1;
      // Keep the warm seams legible down to the last quantum. A fully
      // cooled cell can still supply a cast via conduction on this beat.
      final reserve = source.remainingAt(phase) / source.supply;
      final warmth = reserve > 0 || active ? .25 + .75 * reserve : 0.0;
      yield object(
        cellCentre(v, source),
        size,
        source,
        FractionallySizedBox(
          heightFactor: source.depth,
          alignment: Alignment.bottomCenter,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (a.isCopper(source))
                CustomPaint(painter: Specimen('K', heat: reserve))
              else if (a.isIron(source)) ...[
                fittedSprite('iron', Image.asset('$art/png/iron.png')),
                Opacity(
                  opacity: warmth,
                  child: fittedSprite(
                    'iron',
                    Image.asset('$art/states/png/iron-heated.png'),
                  ),
                ),
              ] else ...[
                Image.asset('$art/png/lava.png'),
                Opacity(
                  opacity: 1 - warmth,
                  child: Image.asset('$art/states/png/lava-cooled.png'),
                ),
                if (source.molten)
                  CustomPaint(
                    painter: LavaBubbles(time, source.column, warmth),
                  ),
              ],
              if (active && widget.showTargets)
                DecoratedBox(decoration: matchGlow(source)),
            ],
          ),
        ),
      );
    }
    for (final MapEntry(key: pool, value: water) in waters.entries) {
      final active = a.visibleActivity(pool) != 0 && phase < 1;
      yield object(
        cellCentre(v, pool),
        size,
        pool,
        Stack(
          fit: StackFit.expand,
          children: [
            if (water.depth > 0)
              CustomPaint(
                painter: pool.sea && a.level.coast != null
                    ? SeaSquare(
                        pool.column,
                        pool.row,
                        a.grid.length,
                        water.depth,
                        animateMaterials ? time : 0,
                        coast: room.level.coast!,
                        lava: lava,
                      )
                    : water,
              ),
            if (!pool.sea && (pool.iceDepth > 0 || pool.iceAt(phase) > 0))
              iceLayer(pool, 0, time),
            if (pool.soluteUnits > 0)
              CustomPaint(painter: BrineRim(water.depth, pool.saturation)),
            if (pool.thaw case final thaw?
                when !pool.sea &&
                    animateMaterials &&
                    thawAge(thaw.step) < IcePainter.duration)
              CustomPaint(
                painter: IcePainter(
                  thaw.warmth,
                  outline: cave.iceOutline(pool.column, pool.row),
                  time: time,
                  age: thawAge(thaw.step),
                  water: water,
                ),
              ),
            if (active && widget.showTargets)
              Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: water.depth,
                  widthFactor: 1,
                  child: DecoratedBox(decoration: matchGlow(pool)),
                ),
              ),
          ],
        ),
      );
    }
    for (final pane in room.panes) {
      final active = a.visibleActivity(pane) != 0 && phase < 1;
      final softness = pane.softnessAt(phase);
      if (softness >= 1) continue;
      final warmth = (pane.receivedAt(phase) / math.max(1, pane.warmup)).clamp(
        0.0,
        1.0,
      );
      yield object(
        cellCentre(v, pane),
        size + .25,
        pane,
        Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: shaders == null ? 1 : 1 - softness,
              child: fittedSprite(
                'glass',
                Image.asset(
                  '${spriteRoot('G', pane.column, pane.initialRow)}/png/glass.png',
                  color: amber.withValues(alpha: .32 * warmth),
                  colorBlendMode: BlendMode.srcATop,
                ),
              ),
            ),

            if (softness > 0 && shaders == null)
              Opacity(
                opacity: softness,
                child: Image.asset('concepts/sprites/png/mglass.png'),
              ),
            if (active && widget.showTargets)
              DecoratedBox(decoration: matchGlow(pane)),
          ],
        ),
      );
    }
  }

  Offset ashCentre(ChamberView v, Deposit pile) =>
      v.position(pile.column + .5, pile.row + .5);

  Widget flight(ChamberView v, Widget nib) {
    final t = widget.ending.value;
    if (t == 1 && a.plan is! CampaignRoom) return const SizedBox.shrink();
    final from = v.position(a.previousX, a.previousY);
    final light = cave.getLight(a.escapedThrough, a.x.floor());
    final travel = v.at(light.dx, light.dy) - from;
    final tangent = Offset(a.vx, a.velocity) * v.cell * Chamber.flightSeconds;
    // Cubic Hermite path. Keep the incoming velocity at the sill,
    // turn towards the light and come to rest at its centre.
    final offset =
        travel * (t * t * (3 - 2 * t)) + tangent * (t * (1 - t) * (1 - t));
    final fade = a.plan is CampaignRoom ? 0.0 : ((t - .5) * 2).clamp(0.0, 1.0);
    return Transform.translate(
      offset: offset,
      child: Opacity(
        opacity: 1 - fade * fade * (3 - 2 * fade),
        child: Stack(children: [nib]),
      ),
    );
  }

  Iterable<Rect> flowTargets(ChamberView v, Flow flow) sync* {
    final sample = motionStep(a, widget.blend);
    final drain = lerpDouble(flow.previousDrain, flow.drain, widget.blend)!;
    if (drain < 1) {
      yield Rect.fromCenter(
        center: v.position(
          flow.x,
          lerpDouble(flow.previousY, flow.y, widget.blend)!,
        ),
        width: v.cell,
        height: v.cell,
      );
    }
    for (final drop in flow.rivulets) {
      final radius = drop.radiusAt(sample);
      if (radius <= 0) continue;
      final size = math.max(16.0, 3 * radius * v.cell);
      yield Rect.fromCenter(
        center: v.position(drop.x, drop.heightAt(widget.blend)),
        width: size,
        height: size,
      );
    }
  }

  Iterable<Rect> focus(ChamberView v, Offset centre) sync* {
    for (final flow in a.flows) {
      if (flow.parent == widget.selected) {
        yield* flowTargets(v, flow);
        return;
      }
    }
    if (widget.selected == Landmark.exit) {
      for (final light in cave.lights) {
        yield Rect.fromCenter(
          center: v.at(light.dx, light.dy),
          width: v.cell * .75,
          height: v.cell * .75,
        );
      }
      return;
    }
    final pair = switch (widget.selected) {
      AirCell cell => (v.position(cell.column + .5, cell.row + .5), v.cell),
      Attempt() when a.outcome != Outcome.escaped => (centre, v.cell),
      Deposit pile => (ashCentre(v, pile), v.cell),
      Body b => (cellCentre(v, b), v.cell),
      HeatSource s => (cellCentre(v, s), v.cell),
      Parcel p when a.particles.contains(p) => (
        _parcel(v, p, widget.blend),
        18.0,
      ),
      _ => null,
    };
    if (pair != null) {
      yield Rect.fromCenter(center: pair.$1, width: pair.$2, height: pair.$2);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final view = widget.view(
        box.biggest,
        MediaQuery.paddingOf(context),
        cave: cave,
      );
      final waters = {for (final b in a.waters) b: poolPainter(b)};
      final bed = a.seedBed;
      if (bed != null) {
        channel ??= SeedChannel(
          cave,
          a.plan as CampaignRoom,
          seed: identityHashCode(a),
        );
      }
      final lava = [
        if (a.frost)
          for (final source in a.sources)
            if (source.isLava && source.remainingAt(phase) > 0)
              (
                Offset(source.column + .5, source.topAt(widget.blend) + .5),
                source.remainingAt(phase) / source.supply,
              ),
      ];
      final spent = a.needsHeat && shownHeat == 0;
      final size = view.cell;
      // Follow the free strip above a pool only while the flame overlaps
      // it. Fade across either bank and blend adjoining cells at their seam.
      final px = x, py = y;
      var tuck = 0.0, lift = 0.0;
      for (final entry in waters.entries) {
        if (a.frost) break;
        final pool = entry.key;
        final side = (px - pool.leftAt(widget.blend) - .5).abs();
        final dy = py - pool.topAt(widget.blend);
        if (side >= .75 || dy <= -.5 || dy >= 1) continue;
        final overlap = Curves.easeInOut.transform(
          ((.75 - side) * 2).clamp(0.0, 1.0),
        );
        final approach = dy <= HeatEngine.crossingDepth
            ? (dy + .5) / (.5 + HeatEngine.crossingDepth)
            : (1 - dy) / (1 - HeatEngine.crossingDepth);
        final weight =
            overlap * Curves.easeInOut.transform(approach.clamp(0.0, 1.0));
        tuck += weight;
        lift +=
            weight * ((1 - entry.value.depth) / 2 - HeatEngine.crossingDepth);
      }
      final escaped = a.outcome == Outcome.escaped;
      final centre = escaped
          ? view.position(a.previousX, a.previousY)
          : a.level.spark
          ? sparkCentre(view, px, py)
          : view.position(px, py + lift);
      final flameSize =
          size *
          (a.frost || a.level.spark ? .8 : 1 - .33 * tuck.clamp(0.0, 1.0));
      final strength = (shownHeat / a.capacity).clamp(0.0, 1.0);
      final motion = !MediaQuery.disableAnimationsOf(context);
      final nib = object(
        centre,
        math.max(48, view.cell),
        a,
        OverflowBox(
          maxWidth: flameSize,
          maxHeight: flameSize,
          minWidth: flameSize,
          minHeight: flameSize,
          // Only the artwork moves. Cargo and hit testing use the full cell.
          child: AnimatedScale(
            scale: a.cargo == null ? 1 : .86,
            alignment: Alignment.topCenter,
            curve: Curves.easeInOut,
            duration: motion
                ? const Duration(milliseconds: 160)
                : Duration.zero,
            child: a.level.lodestone
                ? LodestoneNib(full: a.remaining > 0)
                : a.level.gale
                ? GaleNib(full: a.remaining > 0)
                : a.level.spark
                ? SparkNib(size: flameSize, charged: a.remaining > 0)
                : spent
                ? const SpentNib()
                : a.frost
                ? CustomPaint(
                    foregroundPainter: a.immersion > 3
                        ? IceWarning(
                            a.immersion,
                            a.stallReason == StallReason.frozen,
                          )
                        : null,
                    child: FrostNib(charge: strength),
                  )
                : Image.asset(
                    nibArt,
                    color: Color.lerp(
                      const Color(0xffa16c4a),
                      Colors.white,
                      strength,
                    ),
                    colorBlendMode: BlendMode.modulate,
                  ),
          ),
        ),
      );
      final foreground = ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Listener(
              onPointerDown: (event) =>
                  touch(event, backgroundAt(view, event.localPosition)),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: !canSelect
                    ? null
                    : (event) {
                        final item = backgroundAt(
                          view,
                          event.localPosition,
                          debugTap: true,
                        );
                        if (item != null) widget.onSelect(item);
                      },
              ),
            ),
            if (a.magnet case final field?) ...[
              IgnorePointer(
                child: CustomPaint(
                  painter: FieldLines(field, view.position(0, 0), size),
                ),
              ),
              for (final cell in field.parts)
                object(
                  view.position(cell.$1 + .5, cell.$2 + .5),
                  size,
                  cell,
                  CustomPaint(
                    painter: MagneticFace(field.tile(cell), field.fill(cell)),
                  ),
                ),
            ],
            if (a.gale case final wind?) ...[
              for (final t in wind.tanks.values)
                object(
                  view.position(t.cell.$1 + .5, t.cell.$2 + .5),
                  size,
                  t.cell,
                  CustomPaint(painter: TankFace(t)),
                ),
              IgnorePointer(
                child: CustomPaint(
                  painter: JetTrails(
                    wind,
                    view.cell,
                    view.position(0, 0),
                    motion ? a.step / HeatEngine.hz : 0,
                    widget.showTargets,
                  ),
                ),
              ),
            ],
            if (a.circuit case final circuit?) ...[
              IgnorePointer(
                child: CustomPaint(
                  painter: _CircuitPainter(
                    view,
                    preview?.circuit ?? circuit,
                    switch (widget.selected) {
                      (int x, int y) => (x, y),
                      Body b => (b.column, b.row),
                      _ => null,
                    },
                  ),
                ),
              ),
              for (final (x, y) in circuit.fixed.keys)
                object(view.position(x + .5, y + .5), size, (
                  x,
                  y,
                ), const SizedBox()),
            ],
            for (final tile in a.slip.keys)
              object(
                view.position(tile.$1 + .5, tile.$2 + .5),
                view.cell,
                tile,
                const CustomPaint(painter: Specimen('Z')),
              ),
            for (final light in cave.lights)
              object(
                view.at(light.dx, light.dy),
                math.max(view.cell, 48),
                Landmark.exit,
                const SizedBox(),
              ),
            // The submerged bed continues beneath a moving block. Draw
            // it first so the block remains visible and inspectable.
            if (a.frost) ...[
              ...siphonObjects(view, a, waters, motion, lava: lava),
              // During the final freeze pulse the solver has already sealed
              // the bed. Keep water behind its still advancing ice front.
              if (animateMaterials)
                for (final b in a.bodies)
                  if (b.frozenBed && b.iceAt(phase) < b.iceDepth)
                    Positioned.fromRect(
                      rect: Rect.fromCenter(
                        center: cellCentre(view, b),
                        width: size,
                        height: size,
                      ),
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: SeaSquare(
                            b.column,
                            b.row,
                            a.grid.length,
                            b.iceDepth,
                            sample / HeatEngine.hz,
                            coast: a.level.coast!,
                            lava: lava,
                          ),
                        ),
                      ),
                    ),
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: GlacierPainter(
                      cave,
                      view,
                      iceDepths(),
                      loose: [
                        for (final b in a.bodies)
                          if (b.detached && b.solid && b.meltsToWater)
                            (
                              b.initialColumn,
                              b.initialRow,
                              view.position(
                                b.leftAt(widget.blend),
                                b.topAt(widget.blend),
                              ),
                              b.frozenBed ? b.iceDepth : 1.0,
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            for (final b in a.bodies)
              if (b.solid && a.appearance(b) != Appearance.glass ||
                  b.divisible && animateMaterials && b.quantityAt(sample) > 0)
                if (a.level.spark)
                  object(
                    view.position(b.left + .5, b.top + .5),
                    size,
                    b,
                    const SizedBox(),
                  )
                else
                  block(view, b),
            if (!a.frost) ...siphonObjects(view, a, waters, motion),
            if (a.mounts case final mounts when mounts.isNotEmpty)
              IgnorePointer(
                child: CustomPaint(painter: _FixturePainter(a, view, mounts)),
              ),
            for (final pile in a.deposits.values)
              object(
                ashCentre(view, pile),
                view.cell,
                pile,
                Transform.scale(
                  alignment: Alignment.bottomCenter,
                  scale: math
                      .sqrt(pile.mass / (timberMass * .05))
                      .clamp(.32, 1.0),
                  child: Image.asset(
                    '${spriteRoot('ash', pile.column, pile.row)}/png/ash.png',
                  ),
                ),
              ),
            if (!widget.editing)
              IgnorePointer(
                child: CustomPaint(
                  painter: _Effects(
                    view,
                    a,
                    cave,
                    waters,
                    motion,
                    phase,
                    widget.frame,
                    widget.blend,
                    centre,
                    widget.showLines,
                    _glows,
                    shaders,
                  ),
                ),
              ),
            for (final drop in a.released)
              Positioned.fromRect(
                rect: Rect.fromCircle(
                  center: view.position(
                    drop.xAt(widget.blend),
                    drop.yAt(widget.blend),
                  ),
                  radius: view.cell * drop.radius,
                ),
                child: CargoBead(drop),
              ),
            for (final joint in a.bonds)
              Positioned.fromRect(
                rect: Rect.fromCenter(
                  center: view.position(joint.joint.$1, joint.joint.$2),
                  width: view.cell * .66,
                  height: view.cell * .66,
                ),
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: basalt,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Color.lerp(
                          frostBlue,
                          Colors.redAccent,
                          joint.strain,
                        )!,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.link,
                      color: paper,
                      size: view.cell * .43,
                      semanticLabel:
                          'Bond ${(joint.strain * 100).round()}% worn',
                    ),
                  ),
                ),
              ),
            if (widget.showTargets && a.interactions.isNotEmpty)
              IgnorePointer(
                child: CustomPaint(
                  painter: InteractionLines(
                    view,
                    centre,
                    a.interactions,
                    progress: motion ? phase : .5,
                    strength: widget.highlight,
                  ),
                ),
              ),
            if (escaped) flight(view, nib) else nib,
            if (a.cargo case final held? when !escaped)
              for (final (index, load) in held.loads.indexed)
                Positioned.fromRect(
                  rect: Rect.fromCircle(
                    center:
                        centre +
                        Offset(
                              (index - (held.loads.length - 1) / 2) * .27,
                              .375,
                            ) *
                            flameSize,
                    // The carried badge sits below the eyes. A released
                    // bead uses its full physical radius in the room.
                    radius: math.min(.125, load.radius * .6) * flameSize,
                  ),
                  child: CargoBead(load),
                ),
            if (shaders != null && a.panes.any((b) => b.received > 0))
              IgnorePointer(
                child: CustomPaint(
                  painter: FlowPainter(
                    a,
                    view,
                    widget.blend,
                    phase,
                    shaders!,
                    flameCentre: centre,
                    flameScale: flameSize / size,
                  ),
                ),
              ),
            if (a.needsHeat)
              IgnorePointer(
                child: RepaintBoundary(
                  child: Grain(
                    seed: cave.seed,
                    builder: (grain) => CustomPaint(
                      painter: RockLips(cave, view, grain: grain),
                    ),
                  ),
                ),
              ),
            for (final f in a.flows)
              for (final rect in flowTargets(view, f))
                object(rect.center, rect.width, f.parent, const SizedBox()),
            if (widget.showStarTarget &&
                !widget.editing &&
                widget.selected == null &&
                !escaped)
              if (a.level.starTarget case (final col, final row, final label))
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: view.position(col + .5, row + .5),
                    width: size * .86,
                    height: size * .86,
                  ),
                  child: IgnorePointer(
                    child: Semantics(
                      label: 'Star target, $label',
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: amber, width: 1.5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Align(
                          alignment: Alignment.topRight,
                          child: StarIcon(filled: true, size: size * .32),
                        ),
                      ),
                    ),
                  ),
                ),
            if (widget.onInspect != null || canSelect)
              for (final p in a.particles)
                if (!p.confined)
                  object(
                    _parcel(view, p, widget.blend),
                    16,
                    p,
                    const SizedBox(),
                  ),
            if (widget.selected != null && !widget.editing)
              for (final rect in focus(view, centre))
                Positioned.fromRect(
                  rect: rect,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: teal, width: 2),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      );
      final scenery = widget.scenery;
      return Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: -scenery.top,
            bottom: -scenery.bottom,
            child: RepaintBoundary(
              child: a.level.spark
                  ? CustomPaint(
                      painter: MetalWalls(
                        view.shifted(Offset(0, scenery.top)),
                        cave,
                      ),
                    )
                  : Grain(
                      seed: cave.seed,
                      builder: (grain) => CustomPaint(
                        painter: CavernPainter(
                          cave,
                          view.shifted(Offset(0, scenery.top)),
                          grain,
                          coast: a.level.coast,
                        ),
                      ),
                    ),
            ),
          ),
          if (a.plan case CampaignRoom room)
            IgnorePointer(
              child: CustomPaint(
                painter: PassagePainter(cave, view, room, a.shootProgress),
              ),
            ),
          if (channel case final path?)
            IgnorePointer(
              child: CustomPaint(
                painter: FirstShoot(view, path, a.shootProgress),
              ),
            ),
          if (a.plan == HollowOpening.northDoor)
            IgnorePointer(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: a.step == 0 ? 0 : 1, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 1450),
                curve: Curves.easeInOut,
                builder: (_, t, child) =>
                    CustomPaint(painter: SleepingLamp(view, t)),
              ),
            ),
          foreground,
          if (bed != null)
            IgnorePointer(
              child: CustomPaint(
                painter: FloatingHusk(
                  view,
                  channel!,
                  a.shootProgress,
                  waters[bed.lip(a)]!.depth,
                ),
              ),
            ),
          if (a.plan case CampaignRoom room
              when widget.onPassage != null && !widget.editing)
            for (final link in room.passages)
              Positioned.fromRect(
                rect: Rect.fromCenter(
                  center:
                      view.origin +
                      cave.openings[room.port(link.side)]! * view.scale,
                  width: math.max(45, view.cell),
                  height: math.max(45, view.cell),
                ),
                child: Semantics(
                  button: true,
                  label:
                      '${link.label}, ${a.outletOpen(room.port(link.side)) ? "open" : "blocked"}',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => widget.onPassage!(link),
                  ),
                ),
              ),
        ],
      );
    },
  );
}

/// The same core and canvas as the 144-unit wisp, with closed eyes.
class SpentNib extends StatelessWidget {
  const SpentNib({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size.square(72), painter: _SpentPainter());
}

class _SpentPainter extends CustomPainter {
  const _SpentPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 144);
    final ink = Paint();
    canvas.drawPath(
      Path()
        ..moveTo(68, 48)
        ..cubicTo(47, 24, 84, 32, 74, 8)
        ..cubicTo(98, 30, 64, 30, 68, 48),
      ink..color = const Color(0xffac9990),
    );
    canvas.drawPath(
      Path()
        ..moveTo(27, 86)
        ..cubicTo(30, 58, 57, 64, 52, 44)
        ..quadraticBezierTo(64, 49, 63, 61)
        ..quadraticBezierTo(86, 59, 89, 37)
        ..cubicTo(96, 60, 119, 60, 118, 89)
        ..cubicTo(117, 116, 96, 131, 72, 131)
        ..cubicTo(43, 131, 23, 110, 27, 86),
      ink..color = const Color(0xff554546),
    );
    canvas.drawPath(
      Path()
        ..moveTo(38, 93)
        ..quadraticBezierTo(39, 79, 59, 68)
        ..lineTo(57, 80)
        ..quadraticBezierTo(78, 75, 83, 60)
        ..cubicTo(89, 76, 108, 78, 106, 97)
        ..quadraticBezierTo(103, 123, 72, 123)
        ..quadraticBezierTo(40, 123, 38, 93),
      ink..color = const Color(0xffe7ccb2),
    );
    ink
      ..color = basalt
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    for (final x in [59.0, 85.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x - 6, 97)
          ..quadraticBezierTo(x, 104, x + 6, 97),
        ink,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpentPainter oldDelegate) => false;
}

// Even a one-quantum exchange has a legible marker.
double _power(int amount) =>
    .28 + .72 * math.sqrt((amount.abs() / HeatEngine.maxPulse).clamp(0.0, 1.0));

// Keep a dark edge against paper and ice, and a bright core over rock.
void _thread(
  Canvas canvas,
  Path path,
  double width,
  double strength, {
  Color color = const Color(0xffffcf48),
}) {
  final pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  canvas.drawPath(
    path,
    pen
      ..color = basalt.withValues(alpha: .96 * strength)
      ..strokeWidth = width + 2.4,
  );
  canvas.drawPath(
    path,
    pen
      ..color = color.withValues(alpha: strength)
      ..strokeWidth = width,
  );
}

/// One thread per contact, even when several slots act on the same face.
class InteractionLines extends CustomPainter {
  InteractionLines(
    this.view,
    this.nib,
    Map<Rule, (double, double)> interactions, {
    required this.progress,
    required this.strength,
  }) {
    for (final entry in interactions.entries) {
      if (entry.key.action == HeatAction.transfer) continue;
      final (x, y) = entry.value;
      final contact = view.position(x, y);
      (targets[contact] ??= {}).add(entry.key.action);
    }
  }

  final ChamberView view;
  final Offset nib;
  final double progress, strength;
  final targets = <Offset, Set<GlyphAction>>{};

  @override
  void paint(Canvas canvas, Size size) {
    final cell = view.cell;
    final unit = (cell * .095).clamp(3.5, 7.0);
    final lines = Path();
    final markers = Path();
    for (final entry in targets.entries) {
      final target = entry.key;
      final actions = entry.value;
      final delta = target - nib;
      final length = delta.distance;
      final pickup = actions.contains(PhysicalAction.pickUp);
      final drop = actions.contains(PhysicalAction.drop);

      // A release happens at Nib's position. Leave its ripple there as Nib
      // moves on. A scoop at Nib's feet closes in instead of drawing a ray.
      if (drop || length < cell * .42) {
        final t = drop ? progress : 1 - progress;
        final ring = Rect.fromCircle(
          center: target,
          radius: cell * (.37 + .2 * t),
        );
        for (final angle in [0.0, math.pi]) {
          markers.addArc(ring, angle - .85, 1.7);
        }
        if (actions.length == 1 || length < cell * .42) continue;
      }

      final direction = delta / length;
      final across = Offset(-direction.dy, direction.dx) * unit;
      lines.moveTo(nib.dx, nib.dy);
      lines.lineTo(target.dx, target.dy);
      void arrow(double fraction, double sign) {
        final tip = nib + delta * fraction;
        final back = tip - direction * (sign * unit);
        markers.addPolygon([back + across, tip, back - across], false);
      }

      if (actions.contains(PhysicalAction.push) ||
          actions.contains(HeatAction.give)) {
        arrow(.90, 1);
      }
      if (actions.contains(PhysicalAction.pull) ||
          actions.contains(HeatAction.take)) {
        arrow(.50, -1);
      }
      if (pickup) {
        final bead = Offset.lerp(target, nib, .65 * progress)!;
        markers.addOval(Rect.fromCircle(center: bead, radius: unit * .65));
      }
    }

    _thread(canvas, lines, 2.2, strength);
    _thread(canvas, markers, 2.5, strength, color: paper);
  }

  @override
  bool shouldRepaint(InteractionLines oldDelegate) => true;
}

class _Effects extends CustomPainter {
  const _Effects(
    this.v,
    this.a,
    this.cave,
    this.waters,
    this.motion,
    this.phase,
    this.frame,
    this.blend,
    this.nib,
    this.showLines,
    this.glows,
    this.shaders,
  );
  final ChamberView v;
  final MaterialShaders? shaders;
  final Cavern cave;
  final Map<Body, PoolPainter> waters;
  final double phase, frame, blend;
  final Offset nib;
  final Attempt a;
  final bool motion, showLines;
  final List<_Afterglow> glows;

  void _nearby(Canvas canvas, ChamberView view, int column, int row) {
    final cell = view.cell;
    final area = Rect.fromPoints(
      view.position(column - 1.0, row - 1.0),
      view.position(column + 2.0, row + 2.0),
    );
    canvas.save();
    canvas.clipRect(
      Rect.fromPoints(
        view.position(0, 0),
        view.position(a.grid.first.length.toDouble(), a.grid.length.toDouble()),
      ),
    );
    final pen = Paint()..color = const Color(0x12ff9f23);
    canvas.drawRect(area, pen);
    pen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x86d67927);
    canvas.drawRect(area.deflate(.5), pen);
    for (var i = 1; i < 3; i++) {
      final d = i * cell;
      canvas.drawLine(
        area.topLeft + Offset(d, 0),
        area.bottomLeft + Offset(d, 0),
        pen,
      );
      canvas.drawLine(
        area.topLeft + Offset(0, d),
        area.topRight + Offset(0, d),
        pen,
      );
    }
    for (final b
        in a.visibleCasts
            .where((cast) => cast.rule.reach == Spell.nearby)
            .expand((cast) => cast.transfers.keys)
            .toSet()) {
      final rect = Rect.fromCenter(
        center: view.centreOf(b, blend),
        width: cell,
        height: cell,
      ).deflate(2);
      final shape = RRect.fromRectAndRadius(rect, const Radius.circular(5));
      canvas.drawRRect(
        shape,
        pen
          ..style = PaintingStyle.fill
          ..color = const Color(0x2affb130),
      );
      canvas.drawRRect(
        shape,
        pen
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xc28f4618),
      );
      canvas.drawRRect(
        shape,
        pen
          ..strokeWidth = 1.6
          ..color = const Color(0xffffde78),
      );
    }
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = amber;
    drawMist(
      canvas,
      v,
      cave,
      a,
      motionStep(a, blend) / HeatEngine.hz,
      blend,
      shaders,
    );
    if (motion && a.velocity < -.3 && a.outcome == null) {
      for (int i = 0; i < 3; i++) {
        final t = ((a.step + frame + i * 13) % 39) / 39;
        canvas.drawCircle(
          nib + Offset(math.sin(i * 4) * 3, v.cell * (.24 + t * .40)),
          (1 - t) * 2.6,
          paint,
        );
      }
    }
    if (showLines && motion) {
      final halo = Paint()..style = PaintingStyle.stroke;
      for (final g in glows) {
        final age = ((a.step + frame - g.beat) / HeatEngine.beat - 1) / 2;
        if (age < 0 || age >= 1) continue;
        canvas.drawCircle(
          v.position(g.x, g.y),
          v.cell * (.065 + .25 * g.power * Curves.easeOut.transform(age)),
          halo
            ..strokeWidth = 1 + 1.6 * g.power * (1 - age)
            ..color = amber.withValues(
              alpha: .75 * g.power * (1 - age) * (1 - age),
            ),
        );
      }
    }
    if (showLines &&
        phase < 1 &&
        a.nearbyCentre != null &&
        (a.visibleCasts.any((c) => c.rule.reach == Spell.nearby) ||
            a.interactions.keys.any((r) => r.reach == Spell.nearby))) {
      final (column, row) = a.nearbyCentre!;
      _nearby(canvas, v, column, row);
    }
    Offset contact(ThermalCell cell) => v.position(
      cell.leftAt(blend) + cell.width / 2,
      cell.topAt(blend) +
          1 -
          (waters[cell]?.depth ?? (cell is HeatSource ? 1.0 : .15)),
    );
    for (final cast in a.visibleCasts) {
      if (!showLines || phase >= 1) break;
      for (final b in cast.transfers.keys) {
        final power = _power(cast.transfers[b]!);
        final water = waters[b];
        // Arrow transfers join cell centres so a falling waterline cannot
        // tilt the pulse away from the selected grid direction.
        Offset endpoint(ThermalCell cell) =>
            cast.rule.aimedTransfer ? v.centreOf(cell, blend) : contact(cell);
        final end = endpoint(b);
        // The next cast starts back at the donor. Travel at constant speed
        // and fade the bead at both ends so it never visibly jumps back.
        final progress = phase;
        final opacity = motion
            ? (math.min(phase, 1 - phase) * 6).clamp(0.0, 1.0)
            : 1.0;
        final donor = cast.donor;
        final origin = donor == null ? nib : endpoint(donor);
        final line = Path()..moveTo(origin.dx, origin.dy);
        final Offset pulse;
        if (!cast.rule.aimedTransfer &&
            donor is HeatSource &&
            water != null &&
            a.level == Level.siphon) {
          // Cross the rim above the entry cell, then follow the open gap
          // beneath the pillar to each actual recipient.
          final entry = v.position(
            a.waters.first.column + .5,
            b.row.toDouble(),
          );
          final crest = Offset(entry.dx, origin.dy - v.cell);
          line.quadraticBezierTo(crest.dx, crest.dy, entry.dx, entry.dy);
          if (end.dx > entry.dx) {
            final gap = 1 - water.depth;
            final level = entry.dy + gap * v.cell * .45;
            line
              ..lineTo(entry.dx, level)
              ..lineTo(end.dx, level);
          }
          line.lineTo(end.dx, end.dy);
          final path = line.computeMetrics().first;
          pulse =
              path.getTangentForOffset(path.length * progress)?.position ?? end;
        } else {
          line.lineTo(end.dx, end.dy);
          pulse = Offset.lerp(
            origin,
            end,
            cast.rule.action == HeatAction.take ? 1 - progress : progress,
          )!;
        }
        _thread(canvas, line, 1.4 + .7 * power, .8 + .2 * power);
        void point(Offset at, double radius, Color core, [double alpha = 1]) {
          canvas.drawCircle(
            at,
            radius + 1.1,
            paint..color = basalt.withValues(alpha: alpha),
          );
          canvas.drawCircle(
            at,
            radius,
            paint..color = core.withValues(alpha: alpha),
          );
        }

        if (donor != null) point(origin, 3.5, paper);
        point(end, 1.8 + 1.6 * power, paper);
        point(
          pulse,
          2 + 2 * power,
          a.frost && donor == null ? frostBlue : amber,
          opacity,
        );
        canvas.drawCircle(
          pulse,
          1.6 * power,
          paint..color = paper.withValues(alpha: opacity),
        );
      }
    }
    // The etched edges extend slightly beyond their square collision faces.
    // Clip the smoke to the actual cavern silhouette as it follows a ledge.
    if (a.particles.any((p) => p.buoyant && !p.confined)) {
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addPath(
            cave.rock,
            v.origin,
            matrix4: Matrix4.diagonal3Values(v.scale, v.scale, 1).storage,
          ),
      );
      final smoke = Paint();
      for (final p in a.particles) {
        if (!p.buoyant || p.confined) continue;
        final y = lerpDouble(p.previousY, p.y, blend)!;
        final radius = Parcel.smokeRadius - .08 * math.min(0.0, y);
        canvas.drawCircle(
          _parcel(v, p, blend),
          v.cell * radius * (1 + .3 * math.sin(p.id * 5.1)),
          smoke
            ..color = const Color(0xff7b5444)
                .withValues(alpha: .24 + .09 * math.cos(p.id * 1.7)),
        );
      }
      canvas.restore();
    }
    for (final p in a.particles) {
      if (p.buoyant) continue;
      canvas.save();
      final point = _parcel(v, p, blend);
      canvas.translate(point.dx, point.dy);
      final spin = 4 + 1.5 * math.cos(p.id * 1.7);
      canvas.rotate(p.id * 2.4 + lerpDouble(p.previousY, p.y, blend)! * spin);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: v.cell * (.07 + .02 * math.sin(p.id * 3.7)),
          height: v.cell * (.1 + .025 * math.cos(p.id * 5.1)),
        ),
        paint
          ..color = p.touched
              ? const Color(0xff533931)
              : const Color(0xffc14a1e),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Effects old) => true;
}
