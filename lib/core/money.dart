import 'package:intl/intl.dart';

String formatCents(int cents, String locale) =>
    NumberFormat.currency(locale: locale, symbol: '€').format(cents / 100);

/// Parses "12", "12.5" or "12,50" into cents; null if not a positive amount.
int? parseCents(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || value <= 0 || !value.isFinite) return null;
  return (value * 100).round();
}

/// Parses a rate like "3" or "2,5"; null if negative or not a number.
double? parseRate(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value == null || value < 0 || value > 100 ? null : value;
}

String formatRate(double rate, String locale) =>
    NumberFormat.decimalPattern(locale).format(rate);
