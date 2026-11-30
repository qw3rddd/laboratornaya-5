String money(double n) => n.abs() >= 1e12
    ? n.toStringAsExponential(3)
    : n.toStringAsFixed(2).replaceAll('.', ',');
double? number(String text) {
  final n = double.tryParse(text.trim().replaceAll(',', '.'));
  return n != null && n.isFinite ? n : null;
}
