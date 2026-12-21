import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'cavern.dart';
import 'shaft.dart';
import 'home_screen.dart';
import 'level_book.dart';
import 'room.dart';
import 'settings.dart';

export 'home_screen.dart';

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
  Widget build(BuildContext context) =>
      ready == null ? const LaunchScreen() : GlyphApp(settings: ready);
}

class GlyphApp extends StatelessWidget {
  const GlyphApp({super.key, this.settings});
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
      splashFactory: NoSplash.splashFactory,
    ),
    home: _Home(settings),
  );
}

class _Home extends StatefulWidget {
  const _Home(this.settings);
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

  @override
  Widget build(BuildContext context) => HomeScreen(
    onSettings: () async => refresh(await settings.open(context)),
    child: LevelBook(
      // A fresh set of attempts also returns Home to the top.
      key: ObjectKey(attempts),
      levels: Level.campaign,
      initialLevel: Level.values.asNameMap()[settings.lastLevel],
      attempts: attempts,
      record: settings.record,
      onOpen: open,
    ),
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
