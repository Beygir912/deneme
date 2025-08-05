// lib/utils/formatters.dart

import 'package:intl/intl.dart';
// IconData için gerekli olabilir

String formatCurrency(num value) {
  final formatter = NumberFormat.currency(locale: 'de_DE', symbol: '€', decimalDigits: 0);
  return formatter.format(value);
}

String formatKarakterOzelligi(String text) {
  if (text.isEmpty) return '';
  var result = text.replaceAll('_', ' ');
  return result[0].toUpperCase() + result.substring(1).toLowerCase();
}
// lib/utils/formatters.dart dosyasının sonuna ekle

String formatFollowers(int sayi) {
  if (sayi < 1000) {
    return sayi.toString();
  } else if (sayi < 1000000) {
    double bin = sayi / 1000.0;
    return '${bin.toStringAsFixed(bin.truncateToDouble() == bin ? 0 : 1)}K';
  } else {
    double milyon = sayi / 1000000.0;
    return '${milyon.toStringAsFixed(milyon.truncateToDouble() == milyon ? 0 : 1)}M';
  }
}