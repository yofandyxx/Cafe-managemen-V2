import 'package:intl/intl.dart';

class RupiahFormatter {
  static String format(int amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  static int parse(String formatted) {
    String cleaned = formatted.replaceAll('Rp ', '').replaceAll('.', '');
    return int.tryParse(cleaned) ?? 0;
  }
}