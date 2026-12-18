
class TransactionModel {
  final int? id;
  final String transactionType;
  final String category;
  final String? description;
  final double amount;
  final DateTime transactionDate;
  final String? paymentMethod;
  final String? notes;
  final DateTime? recordedAt;

  TransactionModel({
    this.id,
    required this.transactionType,
    required this.category,
    this.description,
    required this.amount,
    required this.transactionDate,
    this.paymentMethod,
    this.notes,
    this.recordedAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] == null
          ? null
          : int.tryParse(json['id'].toString()),
      transactionType: json['transaction_type']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString(),
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      transactionDate: DateTime.parse(
        json['transaction_date'].toString(),
      ),
      paymentMethod: json['payment_method']?.toString(),
      notes: json['notes']?.toString(),
      recordedAt: json['recorded_at'] == null
          ? null
          : DateTime.tryParse(json['recorded_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transaction_type': transactionType,
      'category': category,
      'description': description,
      'amount': amount,
      'transaction_date':
          transactionDate.toIso8601String().split('T')[0],
      'payment_method': paymentMethod,
      'notes': notes,
    };
  }
}
