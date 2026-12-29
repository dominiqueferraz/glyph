import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'typography.dart';

const _pages = [
  'Every evening, the keeper’s child read to the little flame. It always leaned closer for the pictures.',
  'On the last evening, they left the book behind. At the door, the child stopped.',
  '“I forgot to say goodnight.”',
  'All winter, the little flame kept the last tray of roots warm. Drop by drop, the lamp ran dry.',
  'It was time for spring. Where was the sun? The little flame climbed off the wick to look for it.',
];

String _art(int index) => 'assets/hollow_cube/${index + 1}.webp';

class HomeOptions extends StatelessWidget {
  const HomeOptions({
    super.key,
    required this.onCampaign,
    required this.onFreeLevels,
  });
  static const campaignArt = AssetImage('assets/hollow_cube/campaign.webp');
  static const freeArt = AssetImage('assets/hollow_cube/book.webp');
  final VoidCallback onCampaign, onFreeLevels;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Center(
      child: SizedBox(
        // Keep both banners in view on short landscape windows.
        width: ((box.maxHeight - 16) / .68).clamp(280.0, 528.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Option(
                title: 'Campaign',
                subtitle: 'Hollow Cube',
                colour: const Color(0xff212047),
                art: campaignArt,
                onTap: onCampaign,
              ),
              const SizedBox(height: 16),
              _Option(
                title: 'Free levels',
                colour: const Color(0xff49231c),
                art: freeArt,
                onTap: onFreeLevels,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.title,
    this.subtitle,
    required this.colour,
    required this.art,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final Color colour;
  final AssetImage art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final height = box.maxWidth * .34;
      return Semantics(
        button: true,
        child: Material(
          color: colour,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xffa48659)),
          ),
          child: Ink(
            decoration: BoxDecoration(
              image: DecorationImage(image: art, fit: BoxFit.fill),
            ),
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colour.withValues(alpha: 0),
                    colour.withValues(alpha: .78),
                    colour.withValues(alpha: .53),
                  ],
                  stops: const [.24, .47, 1],
                ),
              ),
              child: InkWell(
                onTap: onTap,
                child: Container(
                  constraints: BoxConstraints(minHeight: height),
                  padding: EdgeInsets.fromLTRB(box.maxWidth * .4, 10, 10, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (subtitle != null)
                              Text(
                                title,
                                style: GameText.caption.copyWith(
                                  color: const Color(0xffffd693),
                                  letterSpacing: 1.1,
                                ),
                              ),
                            Text(
                              subtitle ?? title,
                              style: GameText.pageTitle.copyWith(
                                fontSize: box.maxWidth < 330 ? 22 : 26,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: paper),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class HollowCubePrologue extends StatefulWidget {
  const HollowCubePrologue({super.key});

  @override
  State<HollowCubePrologue> createState() => _HollowCubePrologueState();
}

class _HollowCubePrologueState extends State<HollowCubePrologue> {
  int index = 0;

  bool get last => index == _pages.length - 1;
  void advance() {
    if (last) {
      Navigator.pop(context, true);
    } else {
      setState(() => index++);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              button: true,
              label: 'Page ${index + 1} of ${_pages.length}. ${_pages[index]}',
              hint: last ? 'Enter North Door' : 'Next page',
              child: GestureDetector(
                onTap: advance,
                behavior: HitTestBehavior.opaque,
                child: InteractiveViewer(
                  key: ValueKey(index),
                  child: Center(
                    child: Image.asset(
                      _art(index),
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Semantics(
                label: index == 0 ? 'Back' : 'Previous page',
                child: IconButton(
                  onPressed: index == 0
                      ? () => Navigator.pop(context)
                      : () => setState(() => index--),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
              const SizedBox(width: 16),
              for (var i = 0; i < _pages.length; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == index ? paper : const Color(0xff786859),
                  ),
                ),
              const SizedBox(width: 16),
              Semantics(
                label: last ? 'Enter North Door' : 'Next page',
                child: IconButton(
                  onPressed: advance,
                  icon: const Icon(Icons.arrow_forward_rounded),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
