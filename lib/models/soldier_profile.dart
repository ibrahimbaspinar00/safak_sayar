class SoldierProfile {
  const SoldierProfile({
    required this.fullName,
    required this.hometown,
    required this.dutyCity,
    required this.unitName,
    required this.deliveryDate,
    required this.dischargeDate,
    required this.shortNote,
    this.updatedAt,
  });

  final String fullName;
  final String hometown;
  final String dutyCity;
  final String unitName;
  final DateTime deliveryDate;
  final DateTime dischargeDate;
  final String shortNote;
  final DateTime? updatedAt;

  DateTime get effectiveUpdatedAt => updatedAt ?? dischargeDate;

  SoldierProfile copyWith({
    String? fullName,
    String? hometown,
    String? dutyCity,
    String? unitName,
    DateTime? deliveryDate,
    DateTime? dischargeDate,
    String? shortNote,
    DateTime? updatedAt,
  }) {
    return SoldierProfile(
      fullName: fullName ?? this.fullName,
      hometown: hometown ?? this.hometown,
      dutyCity: dutyCity ?? this.dutyCity,
      unitName: unitName ?? this.unitName,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      dischargeDate: dischargeDate ?? this.dischargeDate,
      shortNote: shortNote ?? this.shortNote,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'hometown': hometown,
      'dutyCity': dutyCity,
      'unitName': unitName,
      'deliveryDate': deliveryDate.toIso8601String(),
      'dischargeDate': dischargeDate.toIso8601String(),
      'shortNote': shortNote,
      'updatedAt': (updatedAt ?? dischargeDate).toIso8601String(),
    };
  }

  factory SoldierProfile.fromJson(Map<String, dynamic> json) {
    final deliveryDate =
        DateTime.tryParse(json['deliveryDate'] as String? ?? '') ??
        DateTime.now();
    final dischargeDate =
        DateTime.tryParse(json['dischargeDate'] as String? ?? '') ??
        DateTime.now();
    final updatedAt =
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? dischargeDate;

    return SoldierProfile(
      fullName: json['fullName'] as String? ?? '',
      hometown: json['hometown'] as String? ?? '',
      dutyCity: json['dutyCity'] as String? ?? '',
      unitName: json['unitName'] as String? ?? '',
      deliveryDate: deliveryDate,
      dischargeDate: dischargeDate,
      shortNote: json['shortNote'] as String? ?? '',
      updatedAt: updatedAt,
    );
  }
}
