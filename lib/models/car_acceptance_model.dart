import 'dart:convert';

class CarAcceptanceModel {
  final int? id;
  final String mileage;
  final String fuelLevel;
  final Map<String, bool> checks;
  final String note;
  final DateTime createdAt;

  CarAcceptanceModel({
    this.id,
    required this.mileage,
    required this.fuelLevel,
    required this.checks,
    required this.note,
    required this.createdAt,
  });

  int get passedCount => checks.values.where((v) => v).length;
  int get totalCount => checks.length;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'mileage': mileage,
        'fuelLevel': fuelLevel,
        'checks': jsonEncode(checks),
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CarAcceptanceModel.fromMap(Map<String, dynamic> map) {
    Map<String, bool> checks = {};
    final rawChecks = map['checks'];
    if (rawChecks is String && rawChecks.isNotEmpty) {
      final decoded = jsonDecode(rawChecks);
      if (decoded is Map) {
        checks = decoded.map(
          (key, value) => MapEntry(key.toString(), value == true),
        );
      }
    }
    return CarAcceptanceModel(
      id: map['id'] as int?,
      mileage: (map['mileage'] ?? '') as String,
      fuelLevel: (map['fuelLevel'] ?? '') as String,
      checks: checks,
      note: (map['note'] ?? '') as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
