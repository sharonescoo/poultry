
class FeedConsumptionModel {
  final int? id;
  final int farmSupplyId;
  final double quantityUsed;
  final String unit;
  final DateTime consumptionDate;
  final String? notes;

  FeedConsumptionModel({
    this.id,
    required this.farmSupplyId,
    required this.quantityUsed,
    required this.unit,
    required this.consumptionDate,
    this.notes,
  });

  factory FeedConsumptionModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return FeedConsumptionModel(
      id: json['id'] == null
          ? null
          : int.tryParse(json['id'].toString()),
      farmSupplyId:
          int.tryParse(json['farm_supply_id'].toString()) ?? 0,
      quantityUsed:
          double.tryParse(json['quantity_used'].toString()) ?? 0.0,
      unit: json['unit']?.toString() ?? '',
      consumptionDate: DateTime.parse(
        json['consumption_date'].toString(),
      ),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'farm_supply_id': farmSupplyId,
      'quantity_used': quantityUsed,
      'unit': unit,
      'consumption_date':
          consumptionDate.toIso8601String().split('T')[0],
      'notes': notes,
    };
  }
}
