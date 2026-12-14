enum Garment {
  straightGown,
  flareGown,
  aLineDress,
  mermaidDress,
  bubu,
  kaftan,
  skirtAndBlouse,
  wrapper,
  trousers,
  shirt,
  jumpsuit,
}

class FabricEstimate {
  const FabricEstimate(
    this.metres,
    this.baseMetres,
    this.wasteMetres,
    this.assumptions,
  );
  final double metres, baseMetres, wasteMetres;
  final String assumptions;
}

/// Transparent planning estimate for 150 cm wide cloth. Uses cut-length multipliers,
/// not a bespoke pattern. Bodice/fit, motif matching and cutting layout vary by tailor.
FabricEstimate estimateFabric({
  required Garment garment,
  required double garmentLengthCm,
  double sleeveLengthCm = 0,
  double allowanceCm = 10,
  double wastePercent = 10,
  double fabricWidthCm = 150,
}) {
  if (!garmentLengthCm.isFinite ||
      !sleeveLengthCm.isFinite ||
      !allowanceCm.isFinite ||
      !wastePercent.isFinite ||
      !fabricWidthCm.isFinite ||
      garmentLengthCm <= 0 ||
      fabricWidthCm <= 0 ||
      allowanceCm < 0 ||
      wastePercent < 0 ||
      wastePercent > 100 ||
      sleeveLengthCm < 0) {
    throw ArgumentError(
      'Enter positive lengths and a waste allowance from 0 to 100%.',
    );
  }
  final multiplier = switch (garment) {
    Garment.straightGown => 2.0,
    Garment.flareGown => 3.0,
    Garment.aLineDress => 2.3,
    Garment.mermaidDress => 2.5,
    Garment.bubu => 2.2,
    Garment.kaftan => 2.2,
    Garment.skirtAndBlouse => 2.2,
    Garment.wrapper => 1.2,
    Garment.trousers => 1.5,
    Garment.shirt => 1.8,
    Garment.jumpsuit => 2.5,
  };
  final widthAdjustment = 150 / fabricWidthCm;
  final base =
      ((garmentLengthCm + allowanceCm) * multiplier / 100) * widthAdjustment +
      (sleeveLengthCm > 0 ? (sleeveLengthCm + allowanceCm) / 100 : 0);
  final waste = base * wastePercent / 100;
  return FabricEstimate(
    base + waste,
    base,
    waste,
    'Planning multiplier $multiplier x garment length; ${allowanceCm.toStringAsFixed(0)} cm cut allowance; sleeve allowance added separately; width scaled from 150 cm. Validate against the pattern and customer measurements.',
  );
}
