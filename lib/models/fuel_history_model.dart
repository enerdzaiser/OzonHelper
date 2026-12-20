class FuelHistoryModel {
  final int? id;
  final double initialMileage;
  final double finalMileage;
  final double fuelPresent;
  final double addLiters;
  final double consumption;
  final List<double> refuelings;
  final double distance;
  final double tripLiters;
  final double available;
  final double balance; // available - tripLiters; + = запас, - = нужно долить
  final DateTime createdAt;

  FuelHistoryModel({
    this.id,
    required this.initialMileage,
    required this.finalMileage,
    required this.fuelPresent,
    required this.addLiters,
    required this.consumption,
    required this.refuelings,
    required this.distance,
    required this.tripLiters,
    required this.available,
    required this.balance,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'initialMileage': initialMileage,
        'finalMileage': finalMileage,
        'fuelPresent': fuelPresent,
        'addLiters': addLiters,
        'consumption': consumption,
        'refuelings': refuelings.join(','),
        'distance': distance,
        'tripLiters': tripLiters,
        'available': available,
        'balance': balance,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FuelHistoryModel.fromMap(Map<String, dynamic> map) {
    final refStr = (map['refuelings'] ?? '') as String;
    final refs = refStr.isEmpty
        ? <double>[]
        : refStr.split(',').map((e) => double.parse(e)).toList();
    return FuelHistoryModel(
      id: map['id'] as int?,
      initialMileage: (map['initialMileage'] as num).toDouble(),
      finalMileage: (map['finalMileage'] as num).toDouble(),
      fuelPresent: (map['fuelPresent'] as num).toDouble(),
      addLiters: (map['addLiters'] as num).toDouble(),
      consumption: (map['consumption'] as num).toDouble(),
      refuelings: refs,
      distance: (map['distance'] as num).toDouble(),
      tripLiters: (map['tripLiters'] as num).toDouble(),
      available: (map['available'] as num).toDouble(),
      balance: (map['balance'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}