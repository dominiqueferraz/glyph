import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/material_guide.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('search covers materials and glyph targets', (tester) async {
    for (final properties in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GuideCatalog(
              key: ValueKey(properties),
              properties: properties,
            ),
          ),
        ),
      );
      for (final name
          in properties
              ? Property.glyphTargets.map((p) => p.label)
              : [
                  for (final part in SparkMaterial.values)
                    part == SparkMaterial.copper ? 'Copper rail' : part.label,
                  'Timber',
                  'Glass',
                  'Slag',
                  'Brine',
                  'Ash',
                  'Steam',
                  'Smoke',
                  'Ice',
                  'Water',
                ]) {
        await tester.enterText(find.byType(TextField), name);
        await tester.pumpAndSettle();
        expect(
          find
              .text(name, findRichText: false)
              .evaluate()
              .where((e) => e.widget is Text),
          isNotEmpty,
          reason: name,
        );
        for (final text in tester.widgetList<Text>(find.byType(Text))) {
          expect(text.data, isNot(matches(r'[0-9¼½%]')), reason: name);
        }
        expect(tester.takeException(), isNull);
      }
      await tester.enterText(find.byType(TextField), 'Thermally conductive');
      await tester.pumpAndSettle();
      expect(find.text('No matches'), findsOneWidget);
    }
  });
}
