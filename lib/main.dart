import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'cavern.dart';
import 'glyph.dart' show ControlBand;
import 'shaft.dart';
import 'home_screen.dart';
import 'hollow_cube.dart';
import 'tutorial_bubble.dart';
import 'typography.dart';
import 'level_book.dart';
import 'room.dart';
import 'settings.dart';

export 'home_screen.dart';

const _hollowCubeEnabled = bool.fromEnvironment('HOLLOW_CUBE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(_Startup(settings: loadSettings(GameSettings.load)));
}

// A failed preferences read should never strand the player on the cover.
Future<GameSettings> loadSettings(Future<GameSettings> Function() read) async {
  try {
    return await read();
  } catch (error) {
    debugPrint('Could not load settings. Using session defaults. $error');
    return GameSettings();
  }
}

class _Startup extends StatefulWidget {
  const _Startup({required this.settings});
  final Future<GameSettings> settings;

  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  GameSettings? ready;
  bool started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (started) return;
    started = true;
    prepare();
  }

  Future<void> prepare() async {
    final binding = WidgetsBinding.instance;
    // Never expose an empty frame while the two layers decode.
    binding.deferFirstFrame();
    try {
      await Future.wait([
        precacheImage(HomeCover.landscape, context),
        precacheImage(HomeCover.mark, context),
        if (_hollowCubeEnabled) ...[
          precacheImage(HomeOptions.campaignArt, context),
          precacheImage(HomeOptions.freeArt, context),
        ],
      ]);
    } finally {
      binding.allowFirstFrame();
    }
    // Submit the inexpensive cover before building MaterialApp. This also
    // gives Android a complete first frame when the system splash exits.
    await binding.endOfFrame;
    final settings = await widget.settings;
    if (!mounted) return;
    setState(() => ready = settings);
  }

  @override
  Widget build(BuildContext context) => ready == null
      ? const LaunchScreen()
      : GlyphApp.fromBuild(settings: ready);
}

class GlyphApp extends StatelessWidget {
  const GlyphApp({super.key, this.settings, this.hollowCube = false});
  const GlyphApp.fromBuild({super.key, this.settings})
    : hollowCube = _hollowCubeEnabled;

  final bool hollowCube;
  final GameSettings? settings;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: gameTitle,
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: amber,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: basalt,
      tooltipTheme: TutorialBubble.tooltipTheme.copyWith(
        // Tooltips live in the overlay, outside the room’s SafeArea.
        margin: EdgeInsets.symmetric(
          horizontal: ControlBand.sideInset(context) + 8,
        ),
      ),
      splashFactory: NoSplash.splashFactory,
    ),
    home: _Home(settings, hollowCube),
  );
}

class _Home extends StatefulWidget {
  const _Home(this.settings, this.hollowCube);
  final bool hollowCube;
  final GameSettings? settings;
  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  var attempts = <Level, Attempt>{};
  late final settings = widget.settings ?? GameSettings();

  void _discardAttempts() {
    for (final attempt in attempts.values) {
      attempt.cancelForecast();
    }
    attempts = {};
  }

  @override
  void dispose() {
    _discardAttempts();
    super.dispose();
  }

  void refresh(SettingsResult? result) {
    if (!mounted) return;
    setState(() {
      if (result == SettingsResult.resetLevels) _discardAttempts();
    });
  }

  Future<void> open(Level level) async {
    settings.rememberLevel(level.name);
    final returning = attempts.containsKey(level);
    final initial = attempts.putIfAbsent(level, () => Attempt(level));
    final result = await Navigator.push<SettingsResult>(
      context,
      MaterialPageRoute(
        builder: (_) => Room(
          settings: settings,
          initial: initial,
          returning: returning,
          introduce: settings.shouldIntroduce(level),
          onAttempt: (a) => attempts[level] = a,
        ),
      ),
    );
    if (mounted && result == SettingsResult.resetLevels) {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
    refresh(result);
  }

  Future<void> campaign() async {
    final navigator = Navigator.of(context);
    final enter = await navigator.push<bool>(
      MaterialPageRoute(builder: (_) => const HollowCubePrologue()),
    );
    if (enter != true || !mounted) return;
    final rooms = HollowOpening.rooms;
    var current = rooms.first;
    final visits = <CampaignRoom, Attempt>{};
    while (mounted) {
      CampaignRoom? next;
      var run = visits[current] ?? Attempt(current);
      final result = await navigator.push<SettingsResult>(
        MaterialPageRoute(
          builder: (_) => Room(
            settings: settings,
            initial: run,
            onAttempt: (attempt) => run = attempt,
            onPassage: (target) => next = target,
          ),
        ),
      );
      run.cancelForecast();
      if (result == SettingsResult.resetLevels) refresh(result);
      if (next == null) return;
      visits[current] = run;
      current = next!;
    }
  }

  Widget levelBook(Future<void> Function(Level) onOpen) => LevelBook(
    key: ObjectKey(attempts),
    levels: Level.campaign,
    initialLevel: Level.values.asNameMap()[settings.lastLevel],
    attempts: attempts,
    record: settings.record,
    onOpen: onOpen,
  );

  void browse() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text('Free levels', style: GameText.pageTitle)),
          body: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 528),
                child: StatefulBuilder(
                  builder: (context, rebuild) => levelBook((level) async {
                    await open(level);
                    if (context.mounted) rebuild(() {});
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => HomeScreen(
    onSettings: () async => refresh(await settings.open(context)),
    child: widget.hollowCube
        ? HomeOptions(onCampaign: campaign, onFreeLevels: browse)
        : levelBook(open),
  );
}

class LaunchScreen extends StatelessWidget {
  const LaunchScreen({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: basalt,
        child: Align(
          alignment: Alignment.topCenter,
          child: HomeCover(
            size: MediaQuery.sizeOf(context),
            compact: MediaQuery.textScalerOf(context).scale(25) > 33,
          ),
        ),
      ),
    ),
  );
}
