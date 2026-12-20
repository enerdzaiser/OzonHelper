class QrCodeModel {
  final int? id;
  final String name;
  final String code;
  final DateTime createdAt;

  QrCodeModel({
    this.id,
    required this.name,
    required this.code,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'code': code,
        'createdAt': createdAt.toIso8601String(),
      };

  factory QrCodeModel.fromMap(Map<String, dynamic> map) => QrCodeModel(
        id: map['id'] as int?,
        name: map['name'] as String,
        code: map['code'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}