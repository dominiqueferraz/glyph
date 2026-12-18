import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/material_guide.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'guide covers every property, circuit part and changing material',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: GuideCatalog())),
        ),
      );
      for (final property in Property.values) {
        expect(find.text(property.label), findsWidgets);
      }
      for (final part in SparkMaterial.values) {
        expect(
          find.text(part == SparkMaterial.copper ? 'Copper rail' : part.label),
          findsOneWidget,
        );
      }
      for (final name in [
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
        expect(find.text(name), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );
}
