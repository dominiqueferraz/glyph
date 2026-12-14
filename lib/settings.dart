import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cavern.dart';
import 'glyph.dart';

class GameSettings {
  GameSettings({this.debug = false, this.lines = true, this._store});

  final SharedPreferencesAsync? _store;
  bool debug;
  bool lines;
  bool get showLines => debug || lines;

  static Future<GameSettings> load() async {
    final store = SharedPreferencesAsync();
    final values = await store.getAll(allowList: {'debug', 'glyphLines'});
    return GameSettings(
      debug: values['debug'] == true,
      lines: values['glyphLines'] != false,
      store: store,
    );
  }

  void setDebug(bool value) {
    debug = value;
    _store?.setBool('debug', value);
  }

  void setLines(bool value) {
    lines = value;
    _store?.setBool('glyphLines', value);
  }

  Future<void> open(BuildContext context) =>
      Navigator.push<void>(context, _SettingsRoute(this));
}

class _SettingsRoute extends MaterialPageRoute<void> {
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
                  const Expanded(
                    child: Text(
                      'Settings',
                      style: TextStyle(
                        color: paper,
                        fontFamily: displayFont,
                        fontFamilyFallback: ['serif'],
                        fontWeight: FontWeight.bold,
                        fontSize: 23,
                      ),
                    ),
                  ),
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
                            : 'Show heat transfer lines and targets',
                        settings.debug
                            ? null
                            : (value) =>
                                  setState(() => settings.setLines(value)),
                      ),
                      const Divider(height: 26, color: Color(0xffdfd0bd)),
                      setting(
                        'Debug mode',
                        settings.debug,
                        'Inspect heat and step through ticks. Cells sharing an edge exchange heat.',
                        (value) => setState(() => settings.setDebug(value)),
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

  Widget setting(
    String title,
    bool value,
    String subtitle,
    ValueChanged<bool>? change,
  ) => SwitchListTile.adaptive(
    contentPadding: EdgeInsets.zero,
    title: Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        color: basalt,
        fontWeight: FontWeight.w600,
      ),
    ),
    subtitle: Text(
      subtitle,
      style: const TextStyle(fontSize: 14, color: Color(0xff6c5446)),
    ),
    value: value,
    onChanged: change,
    activeTrackColor: teal,
  );
}
