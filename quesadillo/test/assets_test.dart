import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quesadillo/widgets/mascot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every mascot image is bundled', () async {
    for (final mood in MascotMood.values) {
      final data = await rootBundle.load(mood.asset);
      expect(data.lengthInBytes, greaterThan(0), reason: mood.asset);
    }
  });
}
