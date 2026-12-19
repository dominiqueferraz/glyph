import 'dart:ui' show DisplayFeatureType;

import 'package:material_ui/material_ui.dart';

import 'cavern.dart' show paper;

/// Size both the room and its overlays from the current window, including
/// when a device opens or a window is resized during a run.
class RoomLayout {
  RoomLayout(MediaQueryData media, {this.glyphsOnLeft = false})
    : safe = media.viewPadding,
      size = media.viewPadding.deflateSize(media.size),
      _sideBySide =
          media.size.width >= media.size.height ||
          media.displayFeatures.any(
            (feature) =>
                (feature.type == DisplayFeatureType.fold ||
                    feature.type == DisplayFeatureType.hinge) &&
                feature.bounds.height > feature.bounds.width,
          );

  final EdgeInsets safe;
  final Size size;

  // Use the whole window for orientation so insets cannot flip the layout.
  final bool _sideBySide;
  bool get split => _sideBySide && size.width >= 600 && size.height >= 500;

  final bool glyphsOnLeft;
  bool get panelFirst => split && glyphsOnLeft;
  double get panelWidth {
    if (!split) return size.width;
    // Count the camera margin toward the panel's share of the window.
    // Keep at least 320 usable pixels for drawing and playback.
    final margin = panelFirst ? safe.left : safe.right;
    return ((size.width + margin) * .44 - margin).clamp(320.0, 480.0);
  }

  EdgeInsets get panelInsets => EdgeInsets.only(
    left: safe.left + (panelFirst ? 0 : size.width - panelWidth),
    right: safe.right + (panelFirst ? size.width - panelWidth : 0),
  );
  EdgeInsets get boardInsets => safe.copyWith(
    left: panelFirst ? 0 : safe.left,
    right: panelFirst ? safe.right : 0,
  );
}

/// Keep the level visible behind star goals and results.
class RoomDialog extends StatelessWidget {
  const RoomDialog({
    super.key,
    required this.child,
    required this.glyphsOnLeft,
  });
  final bool glyphsOnLeft;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layout = RoomLayout(
      MediaQuery.of(context),
      glyphsOnLeft: glyphsOnLeft,
    );
    if (!layout.split) return child;
    return Padding(padding: layout.panelInsets, child: child);
  }
}

/// Keep the standard draggable sheet, with its paper over the controls.
Future<T?> showRoomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required bool glyphsOnLeft,
  bool useSafeArea = false,
  Color? barrierColor,
}) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: false,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  constraints: const BoxConstraints(maxWidth: double.infinity),
  barrierColor: RoomLayout(MediaQuery.of(Navigator.of(context).context)).split
      ? const Color(0x42201a19)
      : barrierColor,
  builder: (context) {
    final layout = RoomLayout(
      MediaQuery.of(context),
      glyphsOnLeft: glyphsOnLeft,
    );
    final sheet = Material(
      color: paper,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Builder(builder: builder),
    );
    if (!layout.split) {
      return useSafeArea ? SafeArea(bottom: false, child: sheet) : sheet;
    }
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(context),
          ),
        ),
        Padding(
          padding: layout.panelInsets,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .removePadding(removeLeft: true, removeRight: true)
                .copyWith(size: Size(layout.panelWidth, layout.size.height)),
            child: SizedBox(width: layout.panelWidth, child: sheet),
          ),
        ),
      ],
    );
  },
);
