import 'package:flutter/material.dart';

class TableCafe {
  int? id;
  String tableNumber;
  String status; // empty, used, reserved

  TableCafe({
    this.id,
    required this.tableNumber,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'table_number': tableNumber,
      'status': status,
    };
  }

  factory TableCafe.fromMap(Map<String, dynamic> map) {
    return TableCafe(
      id: map['id'],
      tableNumber: map['table_number'],
      status: map['status'],
    );
  }

  String get statusText {
    switch (status) {
      case 'empty':
        return 'Kosong';
      case 'used':
        return 'Digunakan';
      case 'reserved':
        return 'Reserved';
      default:
        return 'Kosong';
    }
  }

  Color get statusColor {
    switch (status) {
      case 'empty':
        return Colors.green;
      case 'used':
        return Colors.orange;
      case 'reserved':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
