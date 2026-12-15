import 'package:material_ui/material_ui.dart';

import 'cavern.dart';

class CompletionMark extends StatelessWidget {
  const CompletionMark({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Color(0xffa3dfcf),
    ),
    child: Icon(
      Icons.check_rounded,
      semanticLabel: 'Complete',
      size: size * .85,
      color: basalt,
    ),
  );
}
