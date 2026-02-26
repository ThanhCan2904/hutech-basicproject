class PrescriptionMedicine {
  final String medicineId;
  final String name;
  final String dosage;
  final String type;
  final String use;
  final int price;

  final int morning;
  final int noon;
  final int afternoon;
  final int evening;
  final int days;
  final String note;
  final int total;

  PrescriptionMedicine({
    required this.medicineId,
    required this.name,
    required this.dosage,
    required this.type,
    required this.use,
    required this.price,
    required this.morning,
    required this.noon,
    required this.afternoon,
    required this.evening,
    required this.days,
    required this.note,
    required this.total,
  });

  PrescriptionMedicine copyWith({
    int? days,
    int? total,
  }) {
    return PrescriptionMedicine(
      medicineId: medicineId,
      name: name,
      dosage: dosage,
      type: type,
      use: use,
      price: price,
      morning: morning,
      noon: noon,
      afternoon: afternoon,
      evening: evening,
      days: days ?? this.days,
      note: note,
      total: total ?? this.total,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medicineId': medicineId,
      'name': name,
      'dosage': dosage,
      'type': type,
      'use': use,
      'price': price,
      'morning': morning,
      'noon': noon,
      'afternoon': afternoon,
      'evening': evening,
      'days': days,
      'note': note,
      'total': total,
    };
  }

  factory PrescriptionMedicine.fromMap(Map<String, dynamic> map) {
    return PrescriptionMedicine(
      medicineId: map['medicineId']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      dosage: map['dosage']?.toString() ?? '',
      type: map['type']?.toString() ?? '',
      use: map['use']?.toString() ?? '',
      price: (map['price'] ?? 0) as int,
      morning: (map['morning'] ?? 0) as int,
      noon: (map['noon'] ?? 0) as int,
      afternoon: (map['afternoon'] ?? 0) as int,
      evening: (map['evening'] ?? 0) as int,
      days: (map['days'] ?? 0) as int,
      note: map['note']?.toString() ?? '',
      total: (map['total'] ?? 0) as int,
    );
  }
}
