
class EggProduction {
  final int? id;
  final DateTime productionDate;
  final int traysCollected;
  final int looseEggs;
  final String? notes;

  EggProduction({
    this.id,
    required this.productionDate,
    required this.traysCollected,
    required this.looseEggs,
    this.notes,
  });

  // Convert API JSON response into an EggProduction object.
  factory EggProduction.fromJson(Map<String, dynamic> json) {
    return EggProduction(
      id: json['id'] == null
          ? null
          : int.tryParse(json['id'].toString()),
      productionDate: DateTime.parse(
        json['production_date'].toString(),
      ),
      traysCollected: int.parse(
        json['trays_collected'].toString(),
      ),
      looseEggs: int.parse(
        json['loose_eggs'].toString(),
      ),
      notes: json['notes']?.toString(),
    );
  }

  // Convert EggProduction object into API JSON format.
  Map<String, dynamic> toJson() {
    return {
      'production_date':
          productionDate.toIso8601String().split('T')[0],
      'trays_collected': traysCollected,
      'loose_eggs': looseEggs,
      'notes': notes,
    };
  }
}
