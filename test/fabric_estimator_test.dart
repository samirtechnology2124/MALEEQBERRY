import 'package:flutter_test/flutter_test.dart';
import 'package:maleeqberry/src/services/fabric_estimator.dart';

void main() {
  test('estimates all supported garment choices with stable assumptions', () {
    for (final garment in Garment.values) {
      final estimate = estimateFabric(garment: garment, garmentLengthCm: 140);
      expect(estimate.metres, greaterThan(0));
      expect(estimate.baseMetres, greaterThan(0));
      expect(estimate.wasteMetres, closeTo(estimate.baseMetres * .1, 1e-9));
      expect(estimate.assumptions, contains('Validate against the pattern'));
    }
  });

  test('width, allowance, sleeve and waste inputs affect estimate', () {
    final base = estimateFabric(
      garment: Garment.straightGown,
      garmentLengthCm: 140,
    );
    final narrow = estimateFabric(
      garment: Garment.straightGown,
      garmentLengthCm: 140,
      fabricWidthCm: 120,
    );
    final sleeve = estimateFabric(
      garment: Garment.straightGown,
      garmentLengthCm: 140,
      sleeveLengthCm: 60,
    );
    final allowance = estimateFabric(
      garment: Garment.straightGown,
      garmentLengthCm: 140,
      allowanceCm: 20,
    );
    final waste = estimateFabric(
      garment: Garment.straightGown,
      garmentLengthCm: 140,
      wastePercent: 20,
    );
    expect(narrow.metres, greaterThan(base.metres));
    expect(sleeve.metres, greaterThan(base.metres));
    expect(allowance.metres, greaterThan(base.metres));
    expect(waste.metres, greaterThan(base.metres));
  });

  test('rejects missing or unreasonable input', () {
    expect(
      () => estimateFabric(garment: Garment.kaftan, garmentLengthCm: 0),
      throwsArgumentError,
    );
    expect(
      () => estimateFabric(
        garment: Garment.kaftan,
        garmentLengthCm: 100,
        wastePercent: 101,
      ),
      throwsArgumentError,
    );
    expect(
      () => estimateFabric(
        garment: Garment.kaftan,
        garmentLengthCm: 100,
        fabricWidthCm: 0,
      ),
      throwsArgumentError,
    );
    expect(
      () =>
          estimateFabric(garment: Garment.kaftan, garmentLengthCm: double.nan),
      throwsArgumentError,
    );
  });
}
