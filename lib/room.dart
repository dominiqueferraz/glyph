import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';

import 'cavern.dart';
import 'gale_art.dart';
import 'form_intro.dart';
import 'lodestone_art.dart';
import 'chamber.dart';
import 'completion_mark.dart';
import 'shaft.dart';
import 'glyph.dart';
import 'how_to_play.dart';
import 'inspection.dart';
import 'room_layout.dart';
import 'settings.dart';
import 'tutorial.dart';
import 'tutorial_bubble.dart';
import 'typography.dart';

extension on Outcome {
  bool get needsEdit => this == Outcome.stalled || this == Outcome.loop;
}

extension on Attempt {
  String? get explanation {
    if (outcome == Outcome.loop) return 'Nib would get stuck in a loop.';
    if (stallReason == StallReason.overload) {
      return stoppedAtForecast
          ? 'Nib would take on too much ${form.resource.toLowerCase()}.'
          : 'Too much ${form.resource.toLowerCase()}.';
    }
    if (stallReason == StallReason.depleted) {
      return stoppedAtForecast
          ? 'Nib would run out of ${form.resource.toLowerCase()}.'
          : 'Nib ran out of ${form.resource.toLowerCase()}.';
    }
    if (outcome == Outcome.extinguished) {
      return remaining > 0
          ? 'Nib would run out of heat.'
          : 'Nib ran out of heat.';
    }
    if (outcome != Outcome.stalled) return null;
    if (stallReason == StallReason.timeLimit) {
      return stoppedAtForecast
          ? 'Nib won’t reach the exit in 30 seconds.'
          : 'Nib didn’t reach the exit in 30 seconds.';
    }
    final invalid = unreadable;
    if (invalid >= 0) return 'Nib couldn’t read the drawing.';
    if (stallReason == StallReason.frozen) {
      return stoppedAtForecast
          ? 'Nib would freeze in place.'
          : 'Nib froze in place.';
    }
    return 'Nib can’t get through.';
  }
}

class Room extends StatefulWidget {
  const Room({
    super.key,
    required this.settings,
    required this.initial,
    required this.onAttempt,
    this.onPassage,
    this.returning = false,
    this.introduce = false,
  });
  final ValueChanged<CampaignRoom>? onPassage;
  final GameSettings settings;
  final Attempt initial;
  final bool returning;
  final bool introduce;
  final ValueChanged<Attempt> onAttempt;
  @override
  State<Room> createState() => _RoomState();
}

/// Tells the moving parts of a room that a new frame is ready.
class _Frames extends ChangeNotifier {
  void advance() => notifyListeners();
}

/// Rebuilds one moving part of the room between full rebuilds. With [watch],
/// it skips frames in which the watched value stays the same.
class _Live extends StatefulWidget {
  const _Live(this.frames, {this.watch, required this.builder});
  final Listenable frames;
  final Object? Function()? watch;
  final WidgetBuilder builder;
  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  Object? shown;

  void update() {
    final watch = widget.watch;
    if (watch == null || watch() != shown) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.frames.addListener(update);
  }

  @override
  void didUpdateWidget(_Live old) {
    super.didUpdateWidget(old);
    if (old.frames == widget.frames) return;
    old.frames.removeListener(update);
    widget.frames.addListener(update);
  }

  @override
  void dispose() {
    widget.frames.removeListener(update);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    shown = widget.watch?.call();
    return widget.builder(context);
  }
}

class _RoomState extends State<Room>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker ticker = createTicker(tick);
  late final AnimationController ending = AnimationController(
    vsync: this,
    value: 1,
  )..addListener(updateEnding);
  final frames = _Frames();
  late final boardFrames = Listenable.merge([frames, ending]);
  // The tip in the last full build. It is the only part of the layout that
  // can change while a run plays.
  Prompt? shownPrompt;
  double flightBlend = 1;
  late Attempt a = widget.initial;
  bool directTravel = false;
  bool get campaign => a.plan is CampaignRoom;
  late final bool firstVisit;
  bool get teaching =>
      firstVisit &&
      !widget.settings.debug &&
      !widget.settings.isComplete(a.level);
  Prompt? routePrompt;

  void offerRouteLesson() {
    final lesson = a.level.routeLesson;
    if (campaign ||
        lesson == null ||
        widget.settings.hasSeenRoute(a.level) ||
        widget.settings.record(a.level)?.earned(lesson.goal) == true) {
      return;
    }
    routePrompt = lesson.prompt;
  }

  Duration previous = Duration.zero;
  int remainder = 0;
  // Pausing freezes the fractional pose too. Explicit debugger steps
  // instead display the exact position at the end of that step.
  bool interpolating = false;
  Speed speed = Speed.normal;
  Object? selected;
  static const stepUnits = 4000000;
  double get frame => remainder / stepUnits;
  double get lastBeatMs =>
      HeatEngine.beat * 4000 / (HeatEngine.hz * speed.quarters);
  // A delayed failure can hold the solver at the start of the last cast.
  // Finish painting it during that delay, then resume without replaying it.
  double heldBeat = 0;
  double get finalBeat =>
      (heldBeat + ending.value * (lastBeatMs + 750) / lastBeatMs).clamp(
        0.0,
        1.0,
      );
  double get pulseFrame => finishing
      ? finalBeat * HeatEngine.beat
      : heldBeat > 0
      ? heldBeat * HeatEngine.beat
      : frame;
  bool get finishing =>
      a.outcome == Outcome.extinguished && !a.chargeFailure && finalBeat < 1;

  Future<void> openSettings() async {
    pause();
    final result = await widget.settings.open(context);
    if (!mounted) return;
    if (result == SettingsResult.resetLevels) {
      Navigator.pop(context, result);
      return;
    }
    setState(() => selected = widget.settings.debug ? selected ?? a : null);
  }

  Future<void>? endingInspection;

  void inspect(CellSnapshot cell) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    pause();
    final sheet = showCellProperties(
      context,
      cell,
      run: a,
      glyphsOnLeft: widget.settings.glyphsOnLeft,
    );
    if (ending.isAnimating) {
      endingInspection = sheet;
      ending.stop(canceled: false);
    }
  }

  void select(Object item) {
    pause();
    setState(() => selected = item);
  }

  void step(bool beat) {
    if (a.outcome != null) return;
    pause();
    setState(() {
      remainder = 0;
      interpolating = false;
      final count = beat ? HeatEngine.beat - a.step % HeatEngine.beat : 1;
      for (var i = 0; i < count && a.outcome == null; i++) {
        advance();
      }
    });
    if (a.outcome != null) finish();
  }

  int? editing;
  var playbackLesson = PlaybackLesson();
  // Only use wall time to finish a pulse when the simulation stops.
  late final flash = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addListener(frames.advance);

  // Wait fires once. The dots alone count down its remaining beats.
  Rule? get startingWait {
    final rule = a.waitingRule;
    if (rule?.action case PhysicalAction action
        when action.beats == a.beatsLeft) {
      return rule;
    }
    return null;
  }

  void advance() {
    a.advance();
    if (a.step % HeatEngine.beat == 0 &&
        (a.casts.isNotEmpty ||
            a.interactions.isNotEmpty ||
            startingWait != null)) {
      if (!campaign && a.level.guided) playbackLesson.cast(a);
      flash.value = 1;
      if (!playing) fadeFlash();
    }
  }

  // A frame can land anywhere in a beat. Follow the transfer line's
  // phase, leaving a short gap even when the same glyph fires again.
  double get flashLevel {
    if (flash.value == 0 ||
        a.visibleCasts.isEmpty &&
            a.interactions.isEmpty &&
            startingWait == null) {
      return 0;
    }
    if (MediaQuery.disableAnimationsOf(context)) return flash.value;
    final phase = (a.step % HeatEngine.beat + pulseFrame) / HeatEngine.beat;
    return (1 - phase / .85).clamp(0.0, flash.value);
  }

  void fadeFlash() {
    flash.duration = Duration(milliseconds: math.min(300, lastBeatMs.round()));
    flash.reverse(from: flashLevel);
  }

  double get highlight {
    final level = flashLevel;
    if (editing != null || level == 0 || a.outcome != null && !finishing) {
      return 0;
    }
    if (MediaQuery.disableAnimationsOf(context)) return 1;
    return Curves.easeInOut.transform(level);
  }

  bool get playing => ticker.isActive;

  @override
  void initState() {
    super.initState();
    firstVisit = !widget.returning && !widget.settings.isComplete(a.level);
    if (!firstVisit) offerRouteLesson();
    if (widget.settings.debug) selected = a;
    WidgetsBinding.instance.addObserver(this);
    if (widget.introduce) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await FormIntro.show(context, a.form);
        if (mounted) widget.settings.introduce(a.form);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    flash.dispose();
    ending.dispose();
    ticker.dispose();
    frames.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) pause();
  }

  void tick(Duration elapsed) {
    final dt = elapsed - previous;
    previous = elapsed;
    if (dt > const Duration(seconds: 1)) {
      pause();
      return;
    }
    if (a.needsHeat && a.remaining == 0 && a.step > 0) {
      heldBeat = math.min(
        1,
        heldBeat + dt.inMicroseconds / (1000 * lastBeatMs),
      );
    }
    if (!campaign && a.level.guided) playbackLesson.elapse(dt);
    a.playFrame(dt, widget.settings.failureDelay.duration, () {
      remainder += dt.inMicroseconds * HeatEngine.hz * speed.quarters;
      while (remainder >= stepUnits && a.outcome == null) {
        advance();
        interpolating = true;
        remainder -= stepUnits;
      }
      if (a.outcome != null && a.outcome != Outcome.escaped) remainder = 0;
    }, untilLoop: widget.settings.failureDelay == FailureDelay.untilLoop);
    if (a.outcome != null) {
      ticker.stop();
      fadeFlash();
    }
    if (a.outcome != null || guidance != shownPrompt) {
      setState(() {});
    } else {
      frames.advance();
    }
    if (a.outcome != null) finish(elapsedSteps: frame);
  }

  void updateEnding() {
    if (a.outcome == Outcome.escaped) {
      // Match the interpolation delay of regular playback. The last frame
      // lands exactly on the last simulated pose and stays there.
      final elapsed = ending.value * Chamber.flightSeconds * HeatEngine.hz;
      final steps = math.max(0, elapsed.ceil() - 1);
      a.advanceFlightTo(steps);
      flightBlend = elapsed - steps;
      if (ending.isAnimating) return;
    }
    if (ending.isAnimating) return frames.advance();
    setState(() {});
  }

  Future<void> finish({double elapsedSteps = 0}) async {
    final outcome = a.outcome!;
    final result = widget.settings.finish(a);
    ending.duration = switch (outcome) {
      Outcome.escaped => Duration(
        microseconds: (Chamber.flightSeconds * stepUnits / speed.quarters)
            .round(),
      ),
      Outcome.extinguished when !a.chargeFailure && a.remaining == 0 =>
        Duration(milliseconds: lastBeatMs.round() + 750),
      Outcome.extinguished || Outcome.stalled || Outcome.loop => Duration.zero,
    };
    // Playback renders one step behind the solver. Carry the part of this
    // display frame beyond the last step into the flight, even at 4×.
    final start = outcome == Outcome.escaped
        ? (elapsedSteps / (Chamber.flightSeconds * HeatEngine.hz)).clamp(
            0.0,
            1.0,
          )
        : 0.0;
    await ending.forward(from: start);
    // An inspection can interrupt the flight or the last beat. Resume at
    // the same frame and present the result only once.
    while (endingInspection != null) {
      await endingInspection;
      endingInspection = null;
      if (!mounted) return;
      setState(() {});
      await ending.forward();
    }
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final crossing = a.crossedPassage;
    final target = HollowOpening.roomAt(crossing?.address);
    if (directTravel && crossing != null) {
      directTravel = false;
      arrive(crossing, target);
      return;
    }
    directTravel = false;
    final replay = await showDialog<bool>(
      context: context,
      useSafeArea: false,
      barrierColor: const Color(0x70201a19),
      builder: (context) => RoomDialog(
        glyphsOnLeft: widget.settings.glyphsOnLeft,
        child: _ResultDialog(
          capacity: a.capacity,
          form: a.form,
          outcome: outcome,
          timedOut: a.stallReason == StallReason.timeLimit,
          reason: a.explanation,
          result: result,
          destination: campaign ? target?.title ?? 'Home' : null,
          crossing: crossing,
          returnRoom: campaign && crossing != null && target == null
              ? a.plan.title
              : null,
        ),
      ),
    );
    if (!mounted || replay == null) return;
    if (!replay && crossing != null && target != null) {
      arrive(crossing, target);
      return;
    }
    reset();
    if (!replay) {
      back();
    } else if (outcome.needsEdit) {
      edit(a.repairSlot);
    }
  }

  void pause() {
    if (!playing) return;
    setState(() {
      ticker.stop();
      fadeFlash();
    });
  }

  void reset() => restart(a.marks);

  void restart(List<Inscription> marks) {
    pause();
    directTravel = false;
    setState(() {
      remainder = 0;
      interpolating = false;
      heldBeat = 0;
      flash.reset();
      playbackLesson = PlaybackLesson();
      a.cancelForecast();
      a = Attempt(a.plan, marks);
      if (selected != null) selected = a;
      widget.onAttempt(a);
    });
  }

  void toggle() {
    if (playing) return pause();
    if (a.outcome != null) reset();
    previous = Duration.zero;
    setState(() {
      routePrompt = null;
      if (a.step == 0) interpolating = true;
      ticker.start();
    });
    unawaited(a.forecast);
  }

  void edit(int index) {
    pause();
    setState(() {
      routePrompt = null;
      editing = index;
    });
  }

  void close(Inscription? applied) {
    if (applied != null && applied != a.marks[editing!]) {
      restart([...a.marks]..[editing!] = applied);
    }
    setState(() => editing = null);
  }

  void back() {
    if (editing != null) return close(null);
    pause();
    Navigator.of(context).pop();
  }

  void arrive(CubePassage crossing, CampaignRoom? target) {
    if (target == null) {
      inspectMeter(
        crossing.label,
        crossing.discovery ?? crossing.title,
        scene: crossing.address,
      );
      return;
    }
    pause();
    widget.onPassage?.call(target);
    back();
  }

  void passage(CubePassage link) {
    if (ending.isAnimating ||
        editing != null ||
        !ModalRoute.of(context)!.isCurrent) {
      return;
    }
    final room = a.plan as CampaignRoom;
    final port = room.port(link.side);
    if (!a.outletOpen(port) &&
        !(link.gate == CubeGate.shoot && a.program.isNotEmpty)) {
      inspectMeter(link.label, link.gate.hint);
      return;
    }
    if (a.escapedThrough == port) {
      arrive(link, HollowOpening.roomAt(link.address));
      return;
    }
    pause();
    if (a.outcome != null && a.outcome != Outcome.escaped) reset();
    directTravel = true;
    if (a.step == 0) {
      a = Attempt(room, a.marks, port);
      widget.onAttempt(a);
    } else {
      a.redirect(port);
    }
    remainder = 0;
    toggle();
  }

  void inspectMeter(String title, String body, {String? scene}) {
    pause();
    showRoomSheet<void>(
      glyphsOnLeft: widget.settings.glyphsOnLeft,
      context: context,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 14, 16, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(title, style: GameText.title)),
                  Semantics(
                    label: 'Close',
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),

                      icon: const Icon(Icons.close, color: basalt),
                    ),
                  ),
                ],
              ),
              if (scene != null) _Discovery(scene),
              Text(body, style: GameText.body.copyWith(color: basalt)),
            ],
          ),
        ),
      ),
    );
  }

  static const _pillHeight = 30.0;
  static BoxDecoration pill() => BoxDecoration(
    color: rockBase,
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: const Color(0xff886d52)),
  );

  Widget meter(
    String label,
    String detail,
    Widget icon, {
    String? value,
    double width = RoomControls.meterWidth,
    required EdgeInsets padding,
  }) => Semantics(
    label: label,
    value: value,
    button: widget.settings.debug,
    child: InkWell(
      onTap: widget.settings.debug ? () => inspectMeter(label, detail) : null,
      child: SizedBox(
        width: width,
        height: RoomControls.meterHeight,
        child: Padding(
          // Centre the ink in the pill without reducing the tap target.
          padding: padding.copyWith(
            bottom:
                RoomControls.meterHeight -
                _pillHeight -
                2 * RoomControls.inkInset,
          ),
          child: Center(child: ExcludeSemantics(child: icon)),
        ),
      ),
    ),
  );

  // Paint the new value immediately, then settle the indicator in place.
  // Key by the visible change, so fractional recovery never restarts it.
  Widget pulse(Object value, Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(value),
      duration: const Duration(milliseconds: 155),
      tween: Tween(begin: a.step == 0 ? 1 : 0, end: 1),
      child: child,
      builder: (context, t, child) {
        final lift = math.sin(math.pi * t);
        return Transform.scale(scale: 1 + .04 * lift * lift, child: child);
      },
    );
  }

  Widget starButton(StarRecord? record) {
    Future<void> review() async {
      pause();
      await showStarGoals(
        context,
        a,
        record,
        glyphsOnLeft: widget.settings.glyphsOnLeft,
      );
      if (mounted) setState(offerRouteLesson);
    }

    return Semantics(
      button: true,
      label: 'Star goals, ${record?.count ?? 0} of ${a.level.starCount} stars',
      onTap: review,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: review,
        child: Align(
          alignment: editing == null ? Alignment.topRight : Alignment.center,
          child: Padding(
            padding: EdgeInsets.only(
              top: editing == null ? RoomControls.inkInset : 0,
            ),
            child: Container(
              key: const ValueKey('star-pill'),
              padding: EdgeInsets.symmetric(
                horizontal: editing == null ? 7 : 2,
                vertical: 3.5,
              ),
              decoration: pill(),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: CompletionMark(a.level, record, size: 21),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget header({required bool split}) {
    final complete = !campaign && widget.settings.isComplete(a.level);
    final title = a.plan.title;
    final preview = a.plan != a.level;
    final description = preview ? title : 'Level ${a.level.number}, $title';
    return ControlBand(
      top: true,
      sidePanel: split,
      paperBelow: !split && !a.frost,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: back,
              child: Semantics(
                button: true,
                label: editing != null
                    ? 'Cancel changes'
                    : campaign
                    ? 'Home'
                    : 'Back to levels',
                value: complete ? '$description, complete' : description,
                child: ExcludeSemantics(
                  child: Row(
                    children: [
                      SizedBox(
                        width: split ? 48 : 42,
                        height: 52,
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: paper,
                        ),
                      ),
                      Expanded(
                        child: Align(
                          alignment: split
                              ? Alignment.center
                              : Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xff492d17),
                                  border: Border.all(color: amber, width: 1.4),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    a.plan is CampaignRoom
                                        ? (a.plan as CampaignRoom).address
                                        : preview
                                        ? 'Lab'
                                        : a.level.numberLabel,
                                    style: GameText.levelNumber.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              if (editing == null) const SizedBox(width: 7),
                              if (editing == null)
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      title,
                                      style: GameText.roomName,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!campaign && editing != null)
            SizedBox(
              // A 320-point split panel leaves 62 points between the
              // level badge and three 48-point buttons after padding.
              width: math.min(
                split && widget.settings.tipMode ? 62.0 : 84.0,
                RoomControls.starWidth(a.level),
              ),
              height: RoomControls.starHeight,
              child: starButton(widget.settings.record(a.level)),
            ),
          HelpAndSettings(
            campaign: campaign,
            pause: pause,
            onSettings: openSettings,
            onTips: !campaign && widget.settings.tipMode
                ? () {
                    pause();
                    showStarGoals(
                      context,
                      a,
                      widget.settings.record(a.level),
                      glyphsOnLeft: widget.settings.glyphsOnLeft,
                      tips: true,
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget indicators() => meterPill(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Live(
          frames,
          watch: () => (a.reserve, a.capacity),
          builder: (_) => reserveMeter(),
        ),
        _Live(
          frames,
          watch: () => (momentumBars, momentum),
          builder: (_) => momentumMeter(),
        ),
        _Live(
          frames,
          watch: () => (a.cargo?.mass, a.cargo?.volume, a.bonds.length),
          builder: (_) => cargoMeter(),
        ),
      ],
    ),
  );

  Widget reserveMeter() {
    final reserve = amount(a.reserve);
    final fraction = (a.reserve / a.capacity).clamp(0.0, 1.0);
    final (symbol, tint) = switch (a.form) {
      NibForm.lodestone => (Icons.explore_rounded, const Color(0xffd6b1ff)),
      NibForm.gale => (Icons.air_rounded, const Color(0xff85f5dc)),
      NibForm.flame => (Icons.local_fire_department_rounded, amber),
      NibForm.frost => (Icons.ac_unit_rounded, frostBlue),
      NibForm.spark => (Icons.bolt_rounded, sparkGold),
    };
    final resourceHelp = switch (a.form) {
      NibForm.flame => 'Give spends heat. Take draws it back. Nib slowly recovers heat while the flame is lit.',
      NibForm.frost => 'Starting cold varies. Give to freeze. Take to thaw. Lingering in water can trap Nib in ice.',
      NibForm.lodestone => 'Give powers a winding. Take recovers a pulse. Transfer moves it directly between cells.',
      NibForm.gale =>
        'Give supplies air. Take draws it back. Vents blow until empty.',
      NibForm.spark =>
        'Take stores 2 charge. Give spends 2 to refill a capacitor.',
    };
    final detail = [
      resourceHelp,
      'The run ends at zero or above ${a.capacity}.',
      if (a.level.hasPhysicalGlyphs &&
          a.level.introducesAction(PhysicalAction.bind))
        'Bind costs ${Binding.cost} ${a.form.resource.toLowerCase()}.',
    ].join(' ');
    final color = a.reserve <= 1 || a.reserve > a.capacity
        ? Colors.redAccent
        : tint;
    return meter(
      '${a.form.resource} reserve $reserve',
      detail,
      Row(
        children: [
          Icon(symbol, size: 19, color: color),
          const SizedBox(width: 5),
          Expanded(
            child: pulse(
              reserve,
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 8,
                  color: color,
                  backgroundColor: Colors.white24,
                ),
              ),
            ),
          ),
        ],
      ),
      value: '$reserve of ${a.capacity}',
      width: RoomControls.reserveWidth,
      padding: const EdgeInsets.only(left: 10, right: 3),
    );
  }

  int get momentumBars => a.speed < .03
      ? 0
      : a.speed < .4
      ? 1
      : a.speed < .82
      ? 2
      : 3;

  String get momentum {
    final direction = a.speed == 0
        ? ''
        : a.vx != 0
        ? (a.vx > 0 ? ' right' : ' left')
        : a.velocity < 0
        ? ' upward'
        : ' downward';
    return '${(a.speed * 100).round()}% of a cell per second$direction';
  }

  Widget momentumMeter() {
    final bars = momentumBars;
    return meter(
      'Momentum',
      momentum,
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            TweenAnimationBuilder<double>(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 120),
              tween: Tween(end: i < bars ? 1 : 0),
              curve: Curves.easeOut,
              builder: (context, t, _) => CustomPaint(
                size: const Size(10, 12),
                painter: _MomentumChevron(
                  Color.lerp(const Color(0xff806f65), amber, t)!,
                ),
              ),
            ),
        ],
      ),
      // The bar and first cargo slot each sit 3 px inside their edge.
      padding: EdgeInsets.zero,
    );
  }

  Widget cargoMeter() {
    final cargo = a.cargo;
    final fullness = cargo == null
        ? 0.0
        : math.max(
            cargo.mass / HeatEngine.payloadLimit,
            cargo.volume / Mechanics.capacityVolume,
          );
    return meter(
      'Cargo',
      [
        if (a.bonds.isNotEmpty)
          'Bind uses ${a.bonds.length} of ${Binding.slots} slots.',
        if (cargo != null)
          'Mass ${cargo.mass.toStringAsFixed(2)} of ${a.cargoLimit.toStringAsFixed(2)}. '
              'Volume ${cargo.volume.toStringAsFixed(2)} of ${a.volumeLimit.toStringAsFixed(2)}.'
        else if (a.bonds.isEmpty)
          'Nib is carrying nothing.',
      ].join(' '),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < Binding.slots; i++)
            if (i >= Binding.slots - a.bonds.length)
              const Icon(
                Icons.link,
                size: 12,
                color: frostBlue,
                semanticLabel: 'Bound',
              )
            else
              Container(
                width: 10,
                height: 12,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: const [amber, Colors.transparent],
                    stops: List.filled(
                      2,
                      (fullness * Binding.slots - i).clamp(0.0, 1.0),
                    ),
                  ),
                  border: Border.all(color: silver, width: 1.5),
                ),
              ),
        ],
      ),
      value: a.bonds.isEmpty
          ? null
          : '${a.bonds.length} of ${Binding.slots} slots bound',
      padding: const EdgeInsets.only(right: 8),
    );
  }

  Widget meterPill({required Widget child}) => Stack(
    children: [
      Positioned(
        top: RoomControls.inkInset,
        left: 0,
        right: 0,
        height: _pillHeight,
        child: DecoratedBox(
          key: const ValueKey('meter-pill'),
          decoration: pill(),
        ),
      ),
      child,
    ],
  );

  GlyphCast? castOf(int index) => a.outcome == null || finishing
      ? a.casts.where((c) => c.rule == a.instructions[index]).firstOrNull
      : null;

  double glow(int index) {
    final rule = a.instructions[index];
    // Water can accept a tiny fraction of a pulse as heat spreads.
    if (rule != null &&
        (a.interactions.containsKey(rule) || rule == startingWait)) {
      return highlight;
    }
    final cast = castOf(index);
    return cast != null && a.castInReach(cast)
        ? highlight * math.sqrt(cast.amount / HeatEngine.maxPulse)
        : 0.0;
  }

  Widget glyphInk(int index) => _Live(
    frames,
    watch: () => glow(index),
    builder: (_) => GlyphPulse(
      mark: a.marks[index],
      strength: glow(index),
      assembleDrawings: widget.settings.assembleDrawings,
    ),
  );

  void moveGlyph(int from, int to) {
    final marks = [...a.marks];
    var moving = marks[from];
    marks[from] = const Inscription.empty();
    // The vacated source guarantees a gap even in a full program.
    while (!moving.isEmpty) {
      final displaced = marks[to];
      marks[to] = moving;
      moving = displaced;
      to = (to + 1) % marks.length;
    }
    restart(marks);
  }

  int waitLeft(int index) {
    final rule = a.instructions[index];
    return rule != null && rule == a.waitingRule ? a.beatsLeft : 0;
  }

  Widget glyphSlot(int index, {Size? tile}) => _Live(
    frames,
    watch: () => (
      waitLeft(index),
      widget.settings.debug ? (castOf(index), a.step ~/ HeatEngine.beat) : null,
    ),
    builder: (context) => slotFace(context, index, tile: tile),
  );

  Widget slotFace(BuildContext context, int index, {Size? tile}) {
    final mark = a.marks[index];
    final cast = castOf(index);
    final rule = a.instructions[index];
    final beats = switch (rule?.action) {
      PhysicalAction action => action.beats,
      _ => 0,
    };
    final remaining = waitLeft(index);
    Widget? status() {
      if (beats > 0) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < beats; i++)
              Icon(
                i < remaining ? Icons.circle : Icons.circle_outlined,
                color: i < remaining ? amber : silver,
                size: 10,
              ),
          ],
        );
      }
      if (cast != null && widget.settings.debug) {
        final prefix = cast.coreCost < 0
            ? '+'
            : cast.donor == null
            ? '−'
            : '→';
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: pulse(
            a.step ~/ HeatEngine.beat,
            Text(
              '$prefix${glyphHeat(cast.amount)}',
              style: GameText.smallReading.copyWith(color: amber),
            ),
          ),
        );
      }
      if (mark.isEmpty || campaign) return null;
      return Transform.rotate(
        angle: math.pi / 4,
        child: const SizedBox.square(
          dimension: 6,
          child: ColoredBox(color: amber),
        ),
      );
    }

    final movable = a.marks.length > 1 && !mark.isEmpty;
    final slot = Semantics(
      customSemanticsActions: movable
          ? {
              for (var to = 0; to < a.marks.length; to++)
                if (to != index)
                  CustomSemanticsAction(label: 'Move to slot ${to + 1}'): () =>
                      moveGlyph(index, to),
            }
          : null,
      button: true,
      value: remaining == 0
          ? null
          : '$remaining ${remaining == 1 ? "beat" : "beats"} left',
      label: 'Edit glyph ${index + 1}. ${mark.label}',
      child: InkWell(
        onTap: () => edit(index),
        child: SizedBox(
          width:
              tile?.width ??
              (a.marks.length == 1
                  ? ControlBand.slotWidth(context)
                  : ControlBand.cellWidth(context, a.marks.length)),
          height:
              tile?.height ?? ControlBand.slotHeight(context, a.marks.length),
          child: ExcludeSemantics(
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (tile != null)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: mark.isEmpty
                            ? const Color(0xff272220)
                            : const Color(0xff3a2b20),
                        border: Border.all(
                          color: mark.isEmpty
                              ? const Color(0xff58483b)
                              : Etching.ruleColor,
                          width: mark.isEmpty ? 1 : 1.5,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                SizedBox.square(
                  dimension: tile == null
                      ? 40
                      : (tile.shortestSide - 28).clamp(
                          30.0,
                          mark.isEmpty ? 44.0 : 84.0,
                        ),
                  child: tile == null
                      ? glyphInk(index)
                      : mark.isEmpty
                      ? const Icon(
                          Icons.add_rounded,
                          color: Color(0xffc4af99),
                          size: 30,
                        )
                      : FittedBox(child: glyphInk(index)),
                ),
                if (status() case final indicator?)
                  Positioned(
                    bottom: tile == null ? 0 : 4,
                    height: tile != null
                        ? 16
                        : a.marks.length > 4
                        ? 10
                        : 13,
                    left: 0,
                    right: 0,
                    child: Center(child: indicator),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (a.marks.length == 1) return slot;
    final child = movable
        ? Draggable<(Attempt, int)>(
            data: (a, index),
            onDragStarted: pause,
            maxSimultaneousDrags: 1,
            dragAnchorStrategy: (_, _, _) => const Offset(28, 68),
            feedback: Container(
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: rockBase,
                border: Border.all(color: amber, width: 2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: FittedBox(
                child: thumbnail(
                  mark,
                  assembleDrawings: widget.settings.assembleDrawings,
                ),
              ),
            ),
            childWhenDragging: Opacity(opacity: .25, child: slot),
            child: slot,
          )
        : slot;
    return DragTarget<(Attempt, int)>(
      onWillAcceptWithDetails: (drag) =>
          drag.data.$1 == a && drag.data.$2 != index,
      onAcceptWithDetails: (drag) {
        if (drag.data.$1 == a) moveGlyph(drag.data.$2, index);
      },
      builder: (context, candidates, _) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: candidates.isEmpty
              ? null
              : Border.all(color: amber, width: 2),
          color: candidates.isEmpty ? null : amber.withValues(alpha: .16),
        ),
        child: child,
      ),
    );
  }

  Prompt? get guidance {
    if (campaign) {
      if (editing != null ||
          selected != null ||
          a.outcome != null ||
          playing ||
          a.step != 0) {
        return null;
      }
      if (a.marks.any((m) => !m.isEmpty)) {
        if (a.unreadable >= 0) return a.ready;
        return (title: a.ready.title, detail: 'Release Nib.');
      }
      if (a.plan == HollowOpening.northDoor) {
        return (title: 'Release Nib', detail: 'Or tap an open passage.');
      }
      if (a.plan == HollowOpening.vestibule) {
        return (title: 'Melt the ice', detail: 'What will happen to the cork?');
      }
      return null;
    }
    if (editing != null || selected != null || a.outcome != null) return null;
    if (a.level.guided && a.step == 0 && a.unreadable >= 0) return a.ready;
    if (widget.settings.debug) return null;
    if (!playing && routePrompt != null) return routePrompt;
    if (!teaching) return null;
    if (!a.level.guided) {
      return a.step == 0 && !playing && a.marks.every((m) => m.isEmpty)
          ? a.level.mechanicLesson
          : null;
    }
    if (a.program.isEmpty || (a.step == 0 && !playing)) return a.ready;
    return playbackLesson.guidance(a);
  }

  Widget lessonBubble(Prompt prompt) =>
      TutorialBubble(prompt.title, detail: prompt.detail);

  Widget program(bool inspecting) {
    final count = a.marks.length;
    final prompt = guidance;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, RoomControls.meterHeight, 16, 0),
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = inspecting && box.maxHeight < 180;
          final columns = count <= 3 || (compact && count == 4)
              ? count
              : count ~/ 2;
          final rows = count ~/ columns;
          const gap = 10.0;
          final width = (box.maxWidth - gap * (columns - 1)) / columns;
          final space = box.maxHeight - gap * (rows - 1);
          final margin = inspecting
              ? (space - rows * 48).clamp(0.0, 48.0)
              : 94.0;
          final height = math.min(
            count == 1 ? 184.0 : width,
            (space - margin) / rows,
          );
          final tile = Size(count == 1 ? height : width, height);
          return Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: inspecting ? 0 : 48),
                  child: CustomPaint(
                    foregroundPainter: GlyphBrackets(count, tiles: true),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int row = 0; row < rows; row++) ...[
                          if (row > 0) const SizedBox(height: gap),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (int col = 0; col < columns; col++) ...[
                                if (col > 0) const SizedBox(width: gap),
                                glyphSlot(row * columns + col, tile: tile),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              // Prompts float over the panel. Their presence never sizes the grid.
              if (prompt != null)
                Positioned(
                  bottom:
                      (box.maxHeight - 48 + height * rows + gap * (rows - 1)) /
                          2 +
                      12,
                  left: 0,
                  right: 0,
                  child: Center(child: lessonBubble(prompt)),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget get eraseButton => EraseButton(
    label: 'Erase all glyphs',
    onPressed: a.marks.every((mark) => mark.isEmpty)
        ? null
        : () => restart(const []),
  );

  String get status => a.outcome == Outcome.escaped
      ? 'Nib escaped.'
      : a.chilling != null && a.outcome == null
      ? 'Ice is forming around Nib.'
      : a.explanation ?? '';

  Widget footer(BuildContext context, {required bool split}) {
    final width = split
        ? 48.0
        : ControlBand.controlWidth(context, a.marks.length);
    Widget control(Widget child) =>
        SizedBox.square(dimension: width, child: child);

    final action = playing
        ? 'Pause'
        : a.outcome != null
        ? 'Play again'
        : a.step == 0
        ? 'Release Nib'
        : 'Resume';
    final announcement = _Live(
      frames,
      watch: () => status,
      builder: (_) => Semantics(
        liveRegion: true,
        label: status,
        child: const SizedBox.shrink(),
      ),
    );
    final changeSpeed = Semantics(
      button: true,
      label: 'Playback speed, ${speed.label}',
      hint: 'Change to ${speed.next.label}',
      child: InkWell(
        onTap: () => setState(() => speed = speed.next),
        child: SizedBox.square(
          dimension: width,
          child: Center(
            child: ExcludeSemantics(
              child: FittedBox(
                child: Text(
                  speed.label,
                  style: GameText.number.copyWith(
                    color: speed == Speed.normal ? paper : amber,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (split) {
      return ControlBand(
        sidePanel: true,
        child: Row(
          children: [
            announcement,
            SizedBox.square(dimension: 48, child: eraseButton),
            const SizedBox(width: 10),
            Container(
              width: 76,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xff302a2a),
                borderRadius: BorderRadius.circular(14),
              ),
              child: changeSpeed,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                onLongPressHint: 'Restart with the same glyphs',
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: amber,
                    foregroundColor: basalt,
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: toggle,
                  onLongPress: reset,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 26,
                        ),
                        const SizedBox(width: 6),
                        Text(action, style: GameText.action),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return ControlBand(
      slotCount: a.marks.length,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          announcement,
          Align(alignment: Alignment.centerLeft, child: control(eraseButton)),
          ControlBand.glyphStrip(context, a.marks.length, [
            for (var i = 0; i < a.marks.length; i++) glyphSlot(i),
          ]),
          Align(
            alignment: Alignment.centerRight,
            child: Flex(
              direction: ControlBand.stackPlayback(context, a.marks.length)
                  ? Axis.vertical
                  : Axis.horizontal,
              mainAxisSize: MainAxisSize.min,
              children: [
                changeSpeed,
                control(
                  Center(
                    child: Semantics(
                      onLongPressHint: 'Restart with the same glyphs',
                      child: ActionButton(
                        action,
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        toggle,
                        onLongPress: reset,
                        primary: true,
                        compact: true,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget board(Widget Function(EdgeInsets) buildChamber) {
    final inspected = trackedItem(selected);
    final prompt = guidance;
    // Keep the rock grid and its hit targets in place. Only its backdrop
    // extends past the original board into the control bands.
    final top = Chamber.controlOverlap + (a.frost ? 0 : Etching.paperEdge);
    final bottom = inspected == null ? Chamber.controlOverlap : 0.0;
    final inset = ControlBand.inset(context);
    final scenery = a.frost
        ? EdgeInsets.zero
        : EdgeInsets.only(top: top, bottom: bottom);
    final chamber = buildChamber(scenery);
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          top: -top,
          bottom: -bottom,
          child: ClipPath(
            clipper: _ChamberTrim(footer: inspected == null),
            child: a.frost
                ? chamber
                : Padding(padding: scenery, child: chamber),
          ),
        ),
        if (prompt != null && campaign)
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final room = a.plan as CampaignRoom;
                final view = ChamberView.opening(
                  constraints.biggest,
                  room,
                  meterHeight: RoomControls.bounds(
                    constraints.biggest,
                    room.profile,
                    MediaQuery.paddingOf(context),
                  ).meters.bottom,
                );
                // Float in clear air, below Nib or above the cork.
                final row = room == HollowOpening.vestibule ? .87 : 5.94;
                final height = math.min(64.0, 1.52 * view.cell);
                return Stack(
                  children: [
                    Positioned(
                      top: view.position(0, row).dy - height / 2,
                      height: height,
                      left: inset,
                      right: inset,
                      child: Center(child: lessonBubble(prompt)),
                    ),
                  ],
                );
              },
            ),
          )
        else if (prompt != null)
          Positioned(
            bottom: 10,
            left: inset,
            right: inset + ControlBand.speedInset(context, a.marks.length),
            child: Center(
              child: ConstrainedBox(
                // Leave the bottom row visible above the glyph strip.
                constraints: const BoxConstraints(maxHeight: 60),
                child: lessonBubble(prompt),
              ),
            ),
          ),
      ],
    );
  }

  Widget chamber(EdgeInsets scenery, {EdgeInsets? boardInsets}) => _Live(
    boardFrames,
    builder: (_) => Chamber(
      boardInsets: boardInsets,
      scenery: scenery,
      attempt: a,
      showStarTarget: !campaign,
      onPassage: campaign ? passage : null,
      highlight: highlight,
      editing: editing != null,
      showLines: widget.settings.showLines,
      selected: trackedItem(selected),
      onSelect: select,
      onInspect: inspect,
      frame: pulseFrame,
      ending: ending.view,
      blend: a.outcome == Outcome.escaped
          ? flightBlend
          : interpolating && a.outcome == null
          ? frame
          : 1,
      finishing: finishing,
    ),
  );

  Widget inspector(bool split) => SafeArea(
    child: _Live(
      frames,
      builder: (_) => ColoredBox(
        color: rockBase,
        child: Inspector(
          glyphsOnLeft: widget.settings.glyphsOnLeft,
          sidePanel: split,
          run: a,
          selection: selected!,
          onSelect: select,
          onStep: step,
          pause: pause,
          onClose: () => setState(() {
            widget.settings.setDebug(false);
            selected = null;
          }),
        ),
      ),
    ),
  );

  Widget panel(BuildContext context, bool split) {
    final record = widget.settings.record(a.level);
    final safe = MediaQuery.paddingOf(context);
    final inspecting = trackedItem(selected) != null;

    return Stack(
      children: [
        Column(
          children: [
            AbsorbPointer(
              absorbing: ending.isAnimating,
              child: header(split: split),
            ),
            Expanded(
              child: Column(
                children: [
                  if (split)
                    Expanded(
                      child: editing == null
                          ? AbsorbPointer(
                              absorbing: ending.isAnimating,
                              child: program(inspecting),
                            )
                          : const SizedBox.shrink(),
                    )
                  else
                    Expanded(child: board((scenery) => chamber(scenery))),
                  if (inspecting)
                    Visibility(
                      visible: editing == null,
                      maintainSize: true,
                      maintainState: true,
                      maintainAnimation: true,
                      child: AbsorbPointer(
                        absorbing: ending.isAnimating,
                        child: inspector(split),
                      ),
                    ),
                  Visibility(
                    visible: editing == null,
                    maintainSize: true,
                    maintainState: true,
                    maintainAnimation: true,
                    child: AbsorbPointer(
                      absorbing: ending.isAnimating,
                      child: footer(context, split: split),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (editing == null)
          Positioned(
            top: split ? ControlBand.headerHeight + 6 : RoomControls.top,
            left: split ? 16 : safe.left + RoomControls.gap,
            right: split ? 16 : safe.right + RoomControls.gap,
            child: AbsorbPointer(
              absorbing: ending.isAnimating,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  indicators(),
                  if (!campaign)
                    SizedBox(
                      width: RoomControls.starWidth(a.level),
                      height: RoomControls.starHeight,
                      child: starButton(record),
                    ),
                ],
              ),
            ),
          ),
        if (editing != null) ...[
          Positioned.fill(
            top: ControlBand.headerHeight,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              onTap: () => close(null),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: split
                  ? 1 - 140 / MediaQuery.sizeOf(context).height
                  : .78,
              alignment: Alignment.bottomCenter,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Editor(
                  assembleDrawings: widget.settings.assembleDrawings,
                  sidePanel: split,
                  palette: a.level,
                  teaching: teaching,
                  form: a.form,
                  marks: a.marks,
                  index: editing!,
                  restarting: a.step > 0,
                  close: close,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    shownPrompt = guidance;
    if (routePrompt != null &&
        shownPrompt == routePrompt &&
        !widget.settings.hasSeenRoute(a.level)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && routePrompt != null && shownPrompt == routePrompt) {
          unawaited(widget.settings.markRouteSeen(a.level));
        }
      });
    }
    final media = MediaQuery.of(context);
    final layout = RoomLayout(
      media,
      glyphsOnLeft: widget.settings.glyphsOnLeft,
    );
    final split = layout.split;
    return PopScope(
      canPop: editing == null,
      onPopInvokedWithResult: (popped, result) {
        if (popped) {
          pause();
        } else if (editing != null) {
          close(null);
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: rockBase,
          resizeToAvoidBottomInset: false,
          body: SafeArea(
            top: !split,
            bottom: !split,
            left: split && layout.panelFirst,
            right: split && !layout.panelFirst,
            child: Row(
              textDirection: layout.panelFirst
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (split) ...[
                  Expanded(
                    child: ClipRect(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: editing == null ? null : () => close(null),
                        child: chamber(
                          EdgeInsets.zero,
                          boardInsets: layout.boardInsets,
                        ),
                      ),
                    ),
                  ),
                  VerticalDivider(
                    width: 3,
                    thickness: 2,
                    color: Etching.ruleColor,
                  ),
                ],
                // Keep the same element (and unsaved drawing) across resizes.
                SizedBox(
                  key: const ValueKey('room-panel'),
                  width: split ? layout.panelWidth : media.size.width,
                  child: SafeArea(
                    left: false,
                    right: false,
                    child: Builder(
                      builder: (context) => MediaQuery(
                        // Only the board extends under the side inset.
                        data: split
                            ? MediaQuery.of(context)
                                  .removePadding(
                                    removeLeft: true,
                                    removeRight: true,
                                  )
                                  .copyWith(
                                    size: Size(
                                      layout.panelWidth,
                                      layout.size.height,
                                    ),
                                  )
                            : MediaQuery.of(context),
                        child: Builder(
                          builder: (context) => panel(context, split),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MomentumChevron extends CustomPainter {
  const _MomentumChevron(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - 2, center.dy - 4)
        ..relativeLineTo(4, 4)
        ..relativeLineTo(-4, 4),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_MomentumChevron old) => old.color != color;
}

/// The room extends under the wavy rules without moving either control band.
class _ChamberTrim extends CustomClipper<Path> {
  const _ChamberTrim({required this.footer});
  final bool footer;

  @override
  Path getClip(Size size) {
    final h = size.height;
    // The header paints first, so meet the outside of its dark edge.
    // The footer paints last and already covers the edge of the scene.
    const outerEdge = Etching.ruleWidth / 2 + Etching.ruleEdge;
    final top =
        Etching.lowerRule(
            Chamber.controlOverlap - Etching.ruleInset + outerEdge,
            top: true,
          )
          ..lineTo(400, h)
          ..lineTo(0, h)
          ..close();
    if (footer) {
      final edge =
          Etching.upperRule().shift(Offset(0, h - Chamber.controlOverlap))
            ..lineTo(400, h)
            ..lineTo(0, h)
            ..close();
      top
        ..fillType = PathFillType.evenOdd
        ..addPath(edge, Offset.zero);
    }
    return top.transform(
      Matrix4.diagonal3Values(size.width / 400, 1, 1).storage,
    );
  }

  @override
  bool shouldReclip(_ChamberTrim old) => old.footer != footer;
}

class _Discovery extends StatelessWidget {
  const _Discovery(this.address);
  final String address;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: AspectRatio(
      aspectRatio: 600 / 248,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 1300),
        curve: Curves.easeOut,
        builder: (_, t, child) =>
            CustomPaint(painter: ThresholdScene(address, t)),
      ),
    ),
  );
}

class _ResultDialog extends StatelessWidget {
  final CubePassage? crossing;
  final String? returnRoom;
  final NibForm form;
  final int capacity;
  final bool timedOut;
  final String? destination;
  const _ResultDialog({
    this.destination,
    this.crossing,
    this.returnRoom,
    required this.timedOut,
    required this.capacity,
    required this.form,
    required this.outcome,
    required this.reason,
    required this.result,
  });
  final StarResult? result;
  final String? reason;
  final Outcome outcome;

  @override
  Widget build(BuildContext context) {
    final won = outcome == Outcome.escaped;

    final glimpse = returnRoom != null;
    Widget action(bool retry) {
      if (glimpse && retry) {
        return TextButton.icon(
          style: paperButtonStyle(primary: false),
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.turn_left_rounded, size: 19),
          label: Text('Back to $returnRoom'),
        );
      }
      final primary = retry != won;
      return TextButton.icon(
        style: paperButtonStyle(primary: primary),
        onPressed: () => Navigator.pop(context, retry),
        icon: Icon(
          !retry
              ? destination == null
                    ? Icons.list_rounded
                    : destination == 'Home'
                    ? Icons.home_outlined
                    : Icons.arrow_forward_rounded
              : outcome.needsEdit
              ? Icons.edit_rounded
              : Icons.replay_rounded,
          size: 19,
        ),
        label: Text(
          !retry
              ? destination ?? 'Levels'
              : outcome.needsEdit
              ? 'Edit glyph'
              : 'Retry',
        ),
      );
    }

    return Dialog(
      alignment: const Alignment(0, -.09),
      backgroundColor: paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
      insetPadding:
          EdgeInsets.symmetric(
            horizontal: math.max(16, ControlBand.sideInset(context)),
            vertical: 16,
          ) +
          MediaQuery.paddingOf(context).copyWith(left: 0, right: 0),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: won ? 342 : 286),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      child: Column(
                        children: [
                          if (glimpse) const SizedBox(width: double.infinity),
                          if (!glimpse)
                            CustomPaint(
                              foregroundPainter: _Sparks(won),
                              child: SizedBox.square(
                                dimension: won ? 52 : 66,
                                child: form == NibForm.lodestone
                                    ? const LodestoneNib()
                                    : form == NibForm.gale
                                    ? const GaleNib()
                                    : form == NibForm.spark
                                    ? const SparkNib(size: 52)
                                    : form == NibForm.frost
                                    ? const FrostNib()
                                    : outcome != Outcome.extinguished
                                    ? Image.asset(
                                        nibArt,
                                        excludeFromSemantics: true,
                                      )
                                    : const SpentNib(),
                              ),
                            ),
                          Text(
                            switch (outcome) {
                              Outcome.escaped =>
                                destination == 'Home'
                                    ? crossing?.title ?? 'Level complete!'
                                    : crossing == null
                                    ? 'Level complete!'
                                    : 'Through the North Door',
                              Outcome.stalled =>
                                timedOut ? 'Time limit' : 'Path blocked',
                              Outcome.loop ||
                              Outcome.extinguished => 'Level failed',
                            },
                            textAlign: TextAlign.center,
                            style: GameText.title,
                          ),
                          if (glimpse) _Discovery(crossing!.address),
                          if (crossing?.discovery case final text?)
                            Text(
                              text,
                              textAlign: TextAlign.center,
                              style: GameText.body.copyWith(color: basalt),
                            ),
                          if (result case final win?) ...[
                            PersonalBests(
                              win.record,
                              previous: win.previous,
                              coldCapacity: form == NibForm.frost
                                  ? capacity
                                  : null,
                            ),
                            StarList(win.record, win.goals, result: true),
                          ],
                          if (reason case final message?)
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style: GameText.body.copyWith(
                                color: const Color(0xff6c5042),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 1,
                      right: 1,
                      child: Semantics(
                        label: 'Close',
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: Color(0xff775747),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 18),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 6,
                children: [action(won), action(!won)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sparks extends CustomPainter {
  const _Sparks(this.won);
  final bool won;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 144);
    final ink = Paint();
    if (won) {
      // Align the smile with the face on the wisp's 144-unit canvas.
      canvas.drawOval(
        const Rect.fromLTRB(51, 87, 93, 112),
        ink..color = const Color(0xffffe4a7),
      );
      ink
        ..style = PaintingStyle.stroke
        ..color = basalt
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(
        Path()
          ..moveTo(55, 96)
          ..quadraticBezierTo(60, 86, 65, 96)
          ..moveTo(79, 96)
          ..quadraticBezierTo(84, 86, 89, 96)
          ..moveTo(67, 103)
          ..quadraticBezierTo(72, 110, 77, 103),
        ink,
      );
      ink.style = PaintingStyle.fill;
    }
    for (final side in [-1, 1]) {
      final dx = 72 + side * 83.0;
      final dy = 62.0 + side * 8;
      canvas.drawPath(
        Path()
          ..moveTo(dx, dy - 22)
          ..quadraticBezierTo(dx + 1, dy - 2, dx + 14, dy)
          ..quadraticBezierTo(dx + 1, dy + 2, dx, dy + 22)
          ..quadraticBezierTo(dx - 1, dy + 2, dx - 14, dy)
          ..quadraticBezierTo(dx - 1, dy - 2, dx, dy - 22),
        ink..color = amber,
      );
      canvas.drawCircle(Offset(dx + side * 20, dy + 29), 4, ink..color = teal);
      if (won) {
        canvas.drawCircle(
          Offset(dx - side * 17, dy + 47),
          6,
          ink..color = amber,
        );
        canvas.drawLine(
          Offset(dx + side * 23, dy - 14),
          Offset(dx + side * 37, dy - 24),
          ink
            ..color = const Color(0xffef551a)
            ..strokeWidth = 6
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Sparks old) => old.won != won;
}
