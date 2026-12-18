
class FarmSupplyModel {
  final int? id;
  final String supplyName;
  final String category;
  final int quantityAvailable;
  final String unit;
  final int reorderLevel;
  final String? notes;

  FarmSupplyModel({
    this.id,
    required this.supplyName,
    required this.category,
    required this.quantityAvailable,
    required this.unit,
    required this.reorderLevel,
    this.notes,
  });

  factory FarmSupplyModel.fromJson(Map<String, dynamic> json) {
    return FarmSupplyModel(
      id: json['id'] == null
          ? null
          : int.tryParse(json['id'].toString()),
      supplyName: json['supply_name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      quantityAvailable:
          int.tryParse(json['quantity_available'].toString()) ?? 0,
      unit: json['unit']?.toString() ?? '',
      reorderLevel:
          int.tryParse(json['reorder_level'].toString()) ?? 0,
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'supply_name': supplyName,
      'category': category,
      'quantity_available': quantityAvailable,
      'unit': unit,
      'reorder_level': reorderLevel,
      'notes': notes,
    };
  }
}
