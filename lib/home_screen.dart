import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'glyph.dart' show ActionButton;
import 'how_to_play.dart';

const gameTitle = 'Nib and the Living Script';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.child, required this.onSettings});
  final VoidCallback onSettings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, box) {
            final large = MediaQuery.textScalerOf(context).scale(25) > 33;
            return TweenAnimationBuilder<double>(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 160),
              tween: Tween(begin: 0, end: 1),
              child: HomeCover(size: box.biggest, compact: large),
              builder: (_, opacity, cover) => Column(
                children: [
                  Stack(
                    children: [
                      cover!,
                      Positioned(
                        top: 0,
                        left: 12,
                        child: SafeArea(
                          right: false,
                          bottom: false,
                          child: Opacity(
                            opacity: opacity,
                            child: const HowToPlayButton(),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 12,
                        child: SafeArea(
                          left: false,
                          bottom: false,
                          child: Opacity(
                            opacity: opacity,
                            child: ActionButton(
                              'Settings',
                              Icons.settings_outlined,
                              onSettings,
                              onPaper: true,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Opacity(
                      opacity: opacity,
                      child: SafeArea(
                        top: false,
                        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 528),
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Both native launch and Flutter use the exact same two pre-rendered layers.
/// Only the hills stretch. The wordmark and Nib fit below the status bar.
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
