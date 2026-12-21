import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'gale_art.dart';
import 'lodestone_art.dart';
import 'shaft.dart';
import 'typography.dart';

class FormIntro extends StatelessWidget {
  const FormIntro(this.form, {super.key});
  final NibForm form;

  static Future<void> show(BuildContext context, NibForm form) =>
      showDialog<void>(context: context, builder: (_) => FormIntro(form));

  @override
  Widget build(BuildContext context) {
    final (color, portrait, text) = switch (form) {
      NibForm.flame => (
        amber,
        Image.asset(nibArt),
        'Give heat to light fuel or melt glass. Take heat back from hot objects. Keep the flame above zero.',
      ),
      NibForm.frost => (
        frostBlue,
        const FrostNib(),
        'Give cold to freeze water. Take cold to thaw ice. Keep swimming so ice cannot close around you.',
      ),
      NibForm.spark => (
        const Color(0xfffddd63),
        const SparkNib(size: 88),
        'Connect the metal path. Give 2 charge to an empty capacitor or Take 2 before it fires.',
      ),
      NibForm.gale => (
        const Color(0xff85f5dc),
        const GaleNib(),
        'Give air to a vent to lift light objects. Take back unused air before the jet runs out.',
      ),
      NibForm.lodestone => (
        const Color(0xffd6b1ff),
        const LodestoneNib(),
        'Give a pulse to a winding to move magnets. Take the remaining pulse back before the field fades.',
      ),
    };
    return Dialog(
      backgroundColor: basalt,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: color.withValues(alpha: .55)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 132,
                  height: 132,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        color.withValues(alpha: .38),
                        color.withValues(alpha: .04),
                      ],
                    ),
                    border: Border.all(color: color.withValues(alpha: .38)),
                  ),
                  child: portrait,
                ),
              ),
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: Text(
                  '${form.title} Nib',
                  style: GameText.title.copyWith(color: color, fontSize: 30),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                text,
                textAlign: TextAlign.center,
                style: GameText.body.copyWith(color: paper),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: Colors.white24),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.battery_5_bar_rounded, color: color, size: 18),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      '${form.resource} reserve',
                      textAlign: TextAlign.center,
                      style: GameText.action.copyWith(color: paper),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Give spends ${form.resource.toLowerCase()}. Take restores it. Low reserves recover slowly. Reach zero or exceed the limit and the run ends.',
                textAlign: TextAlign.center,
                style: GameText.detail.copyWith(color: silver),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: basalt,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
