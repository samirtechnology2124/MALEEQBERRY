/// Converts a positive or negative measurement between the app's two units.
/// Callers preserve the selected unit alongside stored values.
double convertMeasurement(double value, String from, String to) {
  if (from != 'cm' && from != 'in') {
    throw ArgumentError.value(from, 'from', 'Use cm or in.');
  }
  if (to != 'cm' && to != 'in') {
    throw ArgumentError.value(to, 'to', 'Use cm or in.');
  }
  if (!value.isFinite) throw ArgumentError.value(value, 'value');
  if (from == to) return value;
  return from == 'cm' ? value / 2.54 : value * 2.54;
}
