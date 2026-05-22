class Transaction {
  int? id;
  String invoiceNumber;
  String date;
  String cashier;
  String tableNumber;
  int subtotal;
  int discount;
  int tax;
  int total;
  String paymentMethod;

  Transaction({
    this.id,
    required this.invoiceNumber,
    required this.date,
    required this.cashier,
    required this.tableNumber,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.paymentMethod,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_number': invoiceNumber,
      'date': date,
      'cashier': cashier,
      'table_number': tableNumber,
      'subtotal': subtotal,
      'discount': discount,
      'tax': tax,
      'total': total,
      'payment_method': paymentMethod,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      invoiceNumber: map['invoice_number'],
      date: map['date'],
      cashier: map['cashier'],
      tableNumber: map['table_number'],
      subtotal: map['subtotal'],
      discount: map['discount'],
      tax: map['tax'],
      total: map['total'],
      paymentMethod: map['payment_method'],
    );
  }
}