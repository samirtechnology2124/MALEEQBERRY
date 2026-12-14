import 'package:flutter_test/flutter_test.dart';
import 'package:maleeqberry/src/services/measurement_units.dart';

void main() {
  test('converts centimetres and inches in both directions', () {
    expect(convertMeasurement(2.54, 'cm', 'in'), closeTo(1, 1e-10));
    expect(convertMeasurement(1, 'in', 'cm'), closeTo(2.54, 1e-10));
  });

  test('keeps values in the same unit unchanged', () {
    expect(convertMeasurement(12.5, 'cm', 'cm'), 12.5);
    expect(convertMeasurement(12.5, 'in', 'in'), 12.5);
  });
}
