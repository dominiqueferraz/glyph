import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cavern.dart';
import 'glyph.dart';
import 'shaft.dart';
import 'typography.dart';

enum SettingsResult { resetLevels }

enum FailureDelay {
  immediate('Immediately', Duration.zero),
  oneSecond('After 1s', Duration(seconds: 1)),
  fiveSeconds('After 5s', Duration(seconds: 5)),
  untilLoop('Until Loop', Duration(seconds: 5));

  const FailureDelay(this.label, this.duration);
  final String label;
  final Duration duration;
}

class GameSettings {
  GameSettings({
    this.debug = false,
    this.lines = true,
    this.tipMode = false,
    this.glyphsOnLeft = false,
    this.assembleDrawings = false,
    this.failureDelay = FailureDelay.oneSecond,
    this.lastLevel,
    Iterable<Level> completed = const [],
    this._store,
  }) : _records = {for (final level in completed) level: const StarRecord()};

  final SharedPreferencesAsync? _store;
  final Map<Level, StarRecord> _records;
  Map<Level, StarRecord> get records => Map.unmodifiable(_records);
  StarRecord? record(Level level) => _records[level];
  Set<Level> get completed => Set.unmodifiable(_records.keys);
  bool isComplete(Level level) => _records.containsKey(level);
  Future<void> _pending = Future.value();

  final _seenRoutes = <Level>{};
  bool hasSeenRoute(Level level) => _seenRoutes.contains(level);

  Future<void> markRouteSeen(Level level) async {
    if (!_seenRoutes.add(level)) return;
    final seen = _seenRoutes.map((l) => l.name).toList();
    _pending = _pending.then(
      (_) => _save((store) => store.setStringList('seenRouteLessons', seen)),
    );
    await _pending;
  }

  final _seenForms = <NibForm>{};
  bool shouldIntroduce(Level level) =>
      level.number % 50 == 1 &&
      !_seenForms.contains(level.form) &&
      !isComplete(level);

  Future<void> introduce(NibForm form) async {
    if (!_seenForms.add(form)) return;
    final seen = _seenForms.map((f) => f.name).toList();
    _pending = _pending.then(
      (_) => _save((store) => store.setStringList('seenForms', seen)),
    );
    await _pending;
  }

  String? lastLevel;
  bool debug;
  bool lines;
  bool tipMode;
  bool glyphsOnLeft;
  bool assembleDrawings;
  FailureDelay failureDelay;
  bool get showLines => debug || lines;

  static Future<GameSettings> load({SharedPreferencesAsync? store}) async {
    store ??= SharedPreferencesAsync();
    final values = await store.getAll(
      allowList: {
        'debug',
        'glyphLines',
        'tipMode',
        'glyphsOnLeft',
        'assembleDrawings',
        'failureDelay',
        'lastLevel',
        'roomStars',
        'seenForms',
        'seenRouteLessons',
      },
    );
    final names = Level.values.asNameMap();
    final last = values['lastLevel'];
    final completed = <Level>{};
    try {
      final saved = await store.getStringList('completedLevels') ?? const [];
      completed.addAll(saved.map((name) => names[name]).whereType<Level>());
    } on TypeError catch (error) {
      debugPrint('Could not read completed levels. $error');
    }
    final settings = GameSettings(
      completed: completed,
      debug: values['debug'] == true,
      assembleDrawings: values['assembleDrawings'] == true,
      glyphsOnLeft: values['glyphsOnLeft'] == true,
      tipMode: values['tipMode'] == true,
      lines: values['glyphLines'] != false,
      failureDelay:
          FailureDelay.values.asNameMap()[values['failureDelay']] ??
          FailureDelay.oneSecond,
      lastLevel: last is String ? last : null,
      store: store,
    );
    if (values['roomStars'] case final String encoded) {
      try {
        final data = jsonDecode(encoded);
        if (data is Map) {
          for (final level in Level.values) {
            if (data[level.name] case final Map<String, dynamic> item) {
              settings._records[level] = StarRecord.fromJson(level, item);
            }
          }
        }
      } on FormatException catch (error) {
        debugPrint('Could not read stars. $error');
      }
    }
    if (values['seenRouteLessons'] case List<Object?> seen) {
      settings._seenRoutes.addAll(
        Level.values.where((l) => seen.contains(l.name)),
      );
    }
    if (values['seenForms'] case List<Object?> seen) {
      settings._seenForms.addAll(
        NibForm.values.where((f) => seen.contains(f.name)),
      );
    }
    return settings;
  }

  // Session changes survive a failed write. Reset is different and must
  // report a failed clear before removing progress from the session.
  Future<void> _save(
    Future<void> Function(SharedPreferencesAsync) write,
  ) async {
    final store = _store;
    if (store == null) return;
    try {
      await write(store);
    } on Exception catch (error) {
      debugPrint('Could not save settings. $error');
    }
  }

  // Queue full snapshots so a slow write cannot overwrite a later escape.
  Future<void> _persist() {
    final snapshot = jsonEncode({
      for (final e in _records.entries) e.key.name: e.value,
    });
    return _pending = _pending.then(
      (_) => _save((store) => store.setString('roomStars', snapshot)),
    );
  }

  StarResult? finish(Attempt run) {
    if (run.plan is CampaignRoom) return null;
    final result = run.score(record(run.level));
    if (result != null) {
      _records[run.level] = result.record;
      _persist();
    }
    return result;
  }

  void rememberLevel(String name) {
    if (lastLevel == name) return;
    lastLevel = name;
    _save((store) => store.setString('lastLevel', name));
  }

  Future<void> resetLevels() async {
    await _pending;
    await _store?.clear(
      allowList: {
        'lastLevel',
        'completedLevels',
        'roomStars',
        'seenForms',
        'seenRouteLessons',
      },
    );
    lastLevel = null;
    _records.clear();
    _seenForms.clear();
    _seenRoutes.clear();
  }

  void setDebug(bool value) {
    debug = value;
    _save((store) => store.setBool('debug', value));
  }

  void setAssembleDrawings(bool value) {
    assembleDrawings = value;
    _save((store) => store.setBool('assembleDrawings', value));
  }

  void setGlyphsOnLeft(bool value) {
    glyphsOnLeft = value;
    _save((store) => store.setBool('glyphsOnLeft', value));
  }

  void setTipMode(bool value) {
    tipMode = value;
    _save((store) => store.setBool('tipMode', value));
  }

  void setLines(bool value) {
    lines = value;
    _save((store) => store.setBool('glyphLines', value));
  }

  void setFailureDelay(FailureDelay value) {
    failureDelay = value;
    _save((store) => store.setString('failureDelay', value.name));
  }

  Future<SettingsResult?> open(BuildContext context) =>
      Navigator.push(context, _SettingsRoute(this));
}

class _SettingsRoute extends MaterialPageRoute<SettingsResult> {
  _SettingsRoute(GameSettings settings)
    : super(builder: (_) => SettingsPage(settings: settings));

  @override
  Duration get transitionDuration => const Duration(milliseconds: 200);

  @override
  Duration get reverseTransitionDuration => transitionDuration;

  // Moving the dark cave walls behind the pale page creates a brief flash.
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Keep the platform's interactive back gesture. Button taps only fade.
    final interactive = popGestureInProgress;
    final opacity = interactive ? kAlwaysCompleteAnimation : animation;
    // Let Home control the status icons while its light sky is dominant.
    if (opacity.value >= .5) {
      child = AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: child,
      );
    }
    return super.buildTransitions(
      context,
      interactive ? animation : kAlwaysCompleteAnimation,
      secondaryAnimation,
      FadeTransition(opacity: opacity, child: child),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.settings});
  final GameSettings settings;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Future<void> confirmReset() async {
    final reset = await showDialog<bool>(
      context: context,
      builder: (_) => _ResetLevelsDialog(widget.settings),
    );
    if (mounted && reset == true) {
      Navigator.pop(context, SettingsResult.resetLevels);
    }
  }

  static final subtitleStyle = GameText.detail.copyWith(
    color: const Color(0xff6c5446),
  );

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return Scaffold(
      body: SafeArea(
        left: false,
        right: false,
        bottom: false,
        child: Column(
          children: [
            ControlBand(
              top: true,
              child: Row(
                children: [
                  ActionButton(
                    'Back',
                    Icons.arrow_back_rounded,
                    () => Navigator.pop(context),
                  ),
                  Expanded(child: Text('Settings', style: GameText.pageTitle)),
                ],
              ),
            ),
            Expanded(
              child: Material(
                color: paper,
                child: SafeArea(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 22,
                    ),
                    children: [
                      setting(
                        'Glyph lines',
                        settings.showLines,
                        settings.debug
                            ? 'Always on in debug mode'
                            : 'Show where each glyph acts',
                        settings.debug
                            ? null
                            : (value) =>
                                  setState(() => settings.setLines(value)),
                      ),
                      const Divider(height: 26, color: Color(0xffdfd0bd)),
                      setting(
                        'Tip mode',
                        settings.tipMode,
                        'Tap the lightbulb in a room for a tip',
                        (value) => setState(() => settings.setTipMode(value)),
                      ),
                      const Divider(height: 26, color: Color(0xffdfd0bd)),
                      Text(
                        'Show loops and failures',
                        style: GameText.label.copyWith(color: basalt),
                      ),
                      const SizedBox(height: 10),
                      delaySelector(settings),
                      if (settings.failureDelay == FailureDelay.untilLoop)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Watch the loop for 3s. Other failures wait 5s.',
                            style: subtitleStyle,
                          ),
                        ),
                      const Divider(height: 26, color: Color(0xffdfd0bd)),
                      setting(
                        'Show drawings as assembled glyphs',
                        settings.assembleDrawings,
                        'Keep your original strokes for editing',
                        (value) =>
                            setState(() => settings.setAssembleDrawings(value)),
                      ),
                      const Divider(height: 26, color: Color(0xffdfd0bd)),
                      setting(
                        'Debug mode',
                        settings.debug,
                        'Hold a cell in either mode to see its properties. Debug mode adds live readings and stepping.',
                        (value) => setState(() => settings.setDebug(value)),
                      ),
                      const Divider(height: 26, color: Color(0xffdfd0bd)),
                      setting(
                        'Glyphs on the left',
                        settings.glyphsOnLeft,
                        'When the board and glyphs are side by side',
                        (value) =>
                            setState(() => settings.setGlyphsOnLeft(value)),
                      ),
                      const Divider(height: 26, color: Color(0xffdfd0bd)),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Reset levels',
                          style: GameText.label.copyWith(color: rust),
                        ),
                        subtitle: Text(
                          settings.debug
                              ? 'Start fresh. Turn off Debug mode to see tutorial prompts.'
                              : 'Start fresh and replay the tutorials',
                          style: subtitleStyle,
                        ),
                        trailing: const Icon(
                          Icons.restart_alt_rounded,
                          color: rust,
                        ),
                        onTap: confirmReset,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget delaySelector(GameSettings settings) => Semantics(
    label: 'Show loops and failures',
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xffffe4b8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: PopupMenuButton<FailureDelay>(
        initialValue: settings.failureDelay,
        color: paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onSelected: (delay) => setState(() => settings.setFailureDelay(delay)),
        itemBuilder: (_) => [
          for (final delay in FailureDelay.values)
            PopupMenuItem(
              value: delay,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      delay.label,
                      style: GameText.label.copyWith(color: basalt),
                    ),
                  ),
                  if (settings.failureDelay == delay)
                    const Icon(Icons.check_rounded, color: teal),
                ],
              ),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  settings.failureDelay.label,
                  style: GameText.label.copyWith(color: basalt),
                ),
              ),
              const Icon(Icons.expand_more_rounded, color: basalt),
            ],
          ),
        ),
      ),
    ),
  );

  Widget setting(
    String title,
    bool value,
    String subtitle,
    ValueChanged<bool>? change,
  ) => SwitchListTile.adaptive(
    contentPadding: EdgeInsets.zero,
    title: Text(title, style: GameText.label.copyWith(color: basalt)),
    subtitle: Text(subtitle, style: subtitleStyle),
    value: value,
    onChanged: change,
    activeTrackColor: teal,
  );
}

class _ResetLevelsDialog extends StatefulWidget {
  const _ResetLevelsDialog(this.settings);
  final GameSettings settings;

  @override
  State<_ResetLevelsDialog> createState() => _ResetLevelsDialogState();
}

class _ResetLevelsDialogState extends State<_ResetLevelsDialog> {
  bool saving = false;
  bool failed = false;

  Future<void> reset() async {
    setState(() => saving = true);
    try {
      await widget.settings.resetLevels();
      if (mounted) Navigator.pop(context, true);
    } on Exception catch (error) {
      debugPrint('Could not reset levels. $error');
      if (!mounted) return;
      setState(() {
        saving = false;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: AlertDialog(
      scrollable: true,
      backgroundColor: paper,
      surfaceTintColor: Colors.transparent,
      title: const Text('Reset all levels?', style: GameText.title),
      content: Text(
        failed
            ? 'Couldn’t reset levels. Please try again.'
            : 'This clears all stars, records, glyphs and paused climbs. '
                  'Your settings stay the same. This can’t be undone.',
        style: GameText.body.copyWith(color: basalt),
      ),
      actionsOverflowButtonSpacing: 8,
      actions: [
        TextButton(
          style: paperButtonStyle(primary: false),
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          style: paperButtonStyle(primary: true),
          onPressed: saving ? null : reset,
          child: Text(saving ? 'Resetting…' : 'Reset levels'),
        ),
      ],
    ),
  );
}
