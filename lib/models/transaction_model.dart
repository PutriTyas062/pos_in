import 'transaction_item_model.dart';

class TransactionModel {
  final String id;
  final String storeId;
  final String? employeeId;
  final String? customerId;
  final String transactionNumber;
  final double subtotal;
  final double discountPercent;
  final double discountAmount;
  final double taxPercent;
  final double taxAmount;
  final double total;
  final String paymentMethod; // 'cash', 'qr', 'transfer', 'debit'
  final double paymentAmount;
  final double changeAmount;
  final String? notes;
  final String status; // 'pending', 'completed', 'cancelled'
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool synced;

  // Relations
  final List<TransactionItemModel>? items;
  final String? customerName;
  final String? employeeName;

  TransactionModel({
    required this.id,
    required this.storeId,
    this.employeeId,
    this.customerId,
    required this.transactionNumber,
    required this.subtotal,
    this.discountPercent = 0,
    this.discountAmount = 0,
    this.taxPercent = 0,
    this.taxAmount = 0,
    required this.total,
    required this.paymentMethod,
    required this.paymentAmount,
    this.changeAmount = 0,
    this.notes,
    this.status = 'completed',
    required this.createdAt,
    required this.updatedAt,
    this.synced = false,
    this.items,
    this.customerName,
    this.employeeName,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      storeId: json['store_id'],
      employeeId: json['employee_id'],
      customerId: json['customer_id'],
      transactionNumber: json['transaction_number'],
      subtotal: _parseDouble(json['subtotal']),
      discountPercent: _parseDouble(json['discount_percent']),
      discountAmount: _parseDouble(json['discount_amount']),
      taxPercent: _parseDouble(json['tax_percent']),
      taxAmount: _parseDouble(json['tax_amount']),
      total: _parseDouble(json['total']),
      paymentMethod: json['payment_method'],
      paymentAmount: _parseDouble(json['payment_amount']),
      changeAmount: _parseDouble(json['change_amount']),
      notes: json['notes'],
      status: json['status'] ?? 'completed',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      synced: json['synced'] ?? false,
      items: json['items'] != null
          ? (json['items'] as List)
                .map((e) => TransactionItemModel.fromJson(e))
                .toList()
          : null,
      customerName: json['customer_name'],
      employeeName: json['employee_name'],
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'employee_id': employeeId,
      'customer_id': customerId,
      'transaction_number': transactionNumber,
      'subtotal': subtotal,
      'discount_percent': discountPercent,
      'discount_amount': discountAmount,
      'tax_percent': taxPercent,
      'tax_amount': taxAmount,
      'total': total,
      'payment_method': paymentMethod,
      'payment_amount': paymentAmount,
      'change_amount': changeAmount,
      'notes': notes,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'synced': synced,
    };
  }

  TransactionModel copyWith({
    String? id,
    String? storeId,
    String? employeeId,
    String? customerId,
    String? transactionNumber,
    double? subtotal,
    double? discountPercent,
    double? discountAmount,
    double? taxPercent,
    double? taxAmount,
    double? total,
    String? paymentMethod,
    double? paymentAmount,
    double? changeAmount,
    String? notes,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? synced,
    List<TransactionItemModel>? items,
    String? customerName,
    String? employeeName,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      employeeId: employeeId ?? this.employeeId,
      customerId: customerId ?? this.customerId,
      transactionNumber: transactionNumber ?? this.transactionNumber,
      subtotal: subtotal ?? this.subtotal,
      discountPercent: discountPercent ?? this.discountPercent,
      discountAmount: discountAmount ?? this.discountAmount,
      taxPercent: taxPercent ?? this.taxPercent,
      taxAmount: taxAmount ?? this.taxAmount,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentAmount: paymentAmount ?? this.paymentAmount,
      changeAmount: changeAmount ?? this.changeAmount,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      synced: synced ?? this.synced,
      items: items ?? this.items,
      customerName: customerName ?? this.customerName,
      employeeName: employeeName ?? this.employeeName,
    );
  }
}
