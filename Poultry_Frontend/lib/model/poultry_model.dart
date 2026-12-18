
class PoultryModel {
  final int? id;
  final String batchCode;
  final String breed;
  final int initialQuantity;
  final int currentQuantity;
  final DateTime dateReceived;
  final String? notes;

  PoultryModel({
    this.id,
    required this.batchCode,
    required this.breed,
    required this.initialQuantity,
    required this.currentQuantity,
    required this.dateReceived,
    this.notes,
  });

  factory PoultryModel.fromJson(Map<String, dynamic> json) {
    return PoultryModel(
      id: json['id'] == null
          ? null
          : int.tryParse(json['id'].toString()),
      batchCode: json['batch_code']?.toString() ?? '',
      breed: json['breed']?.toString() ?? '',
      initialQuantity:
          int.tryParse(json['initial_quantity'].toString()) ?? 0,
      currentQuantity:
          int.tryParse(json['current_quantity'].toString()) ?? 0,
      dateReceived: DateTime.parse(
        json['date_received'].toString(),
      ),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batch_code': batchCode,
      'breed': breed,
      'initial_quantity': initialQuantity,
      'current_quantity': currentQuantity,
      'date_received':
          dateReceived.toIso8601String().split('T')[0],
      'notes': notes,
    };
  }
}
