class AccountModel {
  final int? id;
  final String fullName;
  final String phone;
  final String type; // 'ИП' или 'СМЗ'
  final String note;

  AccountModel({
    this.id,
    required this.fullName,
    required this.phone,
    required this.type,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'fullName': fullName,
        'phone': phone,
        'type': type,
        'note': note,
      };

  factory AccountModel.fromMap(Map<String, dynamic> map) => AccountModel(
        id: map['id'] as int?,
        fullName: map['fullName'] as String,
        phone: map['phone'] as String,
        type: map['type'] as String,
        note: (map['note'] ?? '') as String,
      );
}