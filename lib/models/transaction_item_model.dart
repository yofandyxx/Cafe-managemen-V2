class TransactionItem {
  int? id;
  int transactionId;
  String productName;
  int qty;
  int price;
  int subtotal;

  TransactionItem({
    this.id,
    required this.transactionId,
    required this.productName,
    required this.qty,
    required this.price,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'product_name': productName,
      'qty': qty,
      'price': price,
      'subtotal': subtotal,
    };
  }

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      id: map['id'] as int?,
      transactionId: map['transaction_id'] as int? ?? 0,
      productName: map['product_name'] as String? ?? '',
      qty: map['qty'] as int? ?? 0,
      price: map['price'] as int? ?? 0,
      subtotal: map['subtotal'] as int? ?? 0,
    );
  }
}
