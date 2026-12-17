import 'package:material_ui/material_ui.dart';

import 'cavern.dart' show paper;

/// Size both the room and its overlays from the current window, including
/// when a device opens or a window is resized during a run.
class RoomLayout {
  RoomLayout(MediaQueryData media)
    : safe = media.viewPadding,
      size = media.viewPadding.deflateSize(media.size);

  final EdgeInsets safe;
  final Size size;

  bool get split => size.width >= 600 && size.height >= 500;

  // Let scenery run beneath a one-sided camera and keep the controls
  // against the opposite edge. Use the same side for modal routes.
  bool get panelFirst => split && safe.right > safe.left;
  double get panelWidth =>
      split ? (size.width * .44).clamp(320.0, 480.0) : size.width;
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
  const RoomDialog({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layout = RoomLayout(MediaQuery.of(context));
    if (!layout.split) return child;
    return Padding(padding: layout.panelInsets, child: child);
  }
}

/// Keep the standard draggable sheet, with its paper over the controls.
Future<T?> showRoomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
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
    final layout = RoomLayout(MediaQuery.of(context));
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
