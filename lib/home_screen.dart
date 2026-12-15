import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const gameTitle = 'Pip of the Flame';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, box) {
            final large = MediaQuery.textScalerOf(context).scale(25) > 33;
            return Column(
              children: [
                HomeCover(size: box.biggest, compact: large),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 160),
                    tween: Tween(begin: 0, end: 1),
                    builder: (_, opacity, child) =>
                        Opacity(opacity: opacity, child: child),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: SafeArea(
                          top: false,
                          minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                          child: child,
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
