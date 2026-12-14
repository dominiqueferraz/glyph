import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'cavern.dart';
import 'shaft.dart';
import 'glyph.dart';
import 'room.dart';
import 'settings.dart';

const gameTitle = 'Pip of the Flame';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(_Startup(settings: loadSettings(GameSettings.load)));
}

// A failed preferences read should never strand the player on the cover.
Future<GameSettings> loadSettings(Future<GameSettings> Function() read) async {
  try {
    return await read();
  } on Exception catch (error) {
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
  final attempts = {for (final level in Level.values) level: Attempt(level)};
  late final settings = widget.settings ?? GameSettings();

  Future<void> open(Level level) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => Room(
          settings: settings,
          initial: attempts[level]!,
          onAttempt: (a) => attempts[level] = a,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget levelRow(Level level, bool large) {
    final attempt = attempts[level]!;
    final resume = attempt.step > 0 && attempt.outcome == null;
    return Semantics(
      button: true,
      label: resume
          ? 'Resume ${level.title}'
          : 'Level ${level.index + 1}, ${level.title}',
      excludeSemantics: true,
      onTap: () => open(level),
      child: InkWell(
        onTap: () => open(level),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 21),
          child: Row(
            children: [
              Text(
                (level.index + 1).toString().padLeft(2, '0'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: amber,
                  fontSize: 18,
                ),
              ),
              SizedBox(width: large ? 12 : 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        level.title,
                        style: const TextStyle(
                          fontFamily: displayFont,
                          fontFamilyFallback: ['serif'],
                          fontWeight: FontWeight.bold,
                          color: paper,
                          fontSize: 27,
                        ),
                      ),
                    ),
                    if (resume)
                      const Text(
                        'Resume',
                        style: TextStyle(color: Color(0xffb1dcd4)),
                      ),
                  ],
                ),
              ),
              const CircleAvatar(
                backgroundColor: amber,
                foregroundColor: basalt,
                radius: 22,
                child: Icon(Icons.play_arrow_rounded, size: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, box) {
            final large = MediaQuery.textScalerOf(context).scale(25) > 33;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                HomeCover(size: box.biggest, compact: large),
                TweenAnimationBuilder<double>(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 160),
                  tween: Tween(begin: 0, end: 1),
                  builder: (_, opacity, child) =>
                      Opacity(opacity: opacity, child: child),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 540),
                      child: SafeArea(
                        top: false,
                        minimum: EdgeInsets.symmetric(
                          horizontal: box.maxWidth * .078,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'LEVELS',
                                    style: TextStyle(
                                      fontSize: 13,
                                      letterSpacing: 3,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xffe3cdb0),
                                    ),
                                  ),
                                ),
                                ActionButton(
                                  'Settings',
                                  Icons.settings_outlined,
                                  () => settings.open(context),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Divider(height: 1, color: Color(0x88fdf1df)),
                            for (final level in Level.values) ...[
                              levelRow(level, large),
                              const Divider(
                                height: 1,
                                color: Color(0x88fdf1df),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Both native launch and Flutter use the exact same two pre-rendered layers.
/// Only the hills stretch. The wordmark and Pip fit below the status bar.
class HomeCover extends StatelessWidget {
  const HomeCover({super.key, required this.size, this.compact = false});
  final Size size;
  final bool compact;

  static const _catalog = 'ios/Glyph/Assets.xcassets';
  static const landscape = ExactAssetImage(
    '$_catalog/LaunchImage.imageset/LaunchImage@3x.png',
  );
  static const mark = ExactAssetImage(
    '$_catalog/LaunchMark.imageset/LaunchMark@3x.png',
  );

  @override
  Widget build(BuildContext context) {
    final height = math.min(
      size.height * (compact ? .39 : .52),
      size.width * 1.12,
    );
    return Semantics(
      header: true,
      label: gameTitle,
      child: SizedBox(
        width: size.width,
        height: height,
        child: const Stack(
          fit: StackFit.expand,
          children: [
            Image(
              image: landscape,
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
            Image(image: mark, fit: BoxFit.contain, excludeFromSemantics: true),
          ],
        ),
      ),
    );
  }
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
