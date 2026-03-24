class SoldierProfile {
  const SoldierProfile({
    required this.fullName,
    required this.hometown,
    required this.dutyCity,
    required this.unitName,
    required this.deliveryDate,
    required this.dischargeDate,
    required this.shortNote,
  });

  final String fullName;
  final String hometown;
  final String dutyCity;
  final String unitName;
  final DateTime deliveryDate;
  final DateTime dischargeDate;
  final String shortNote;

  SoldierProfile copyWith({
    String? fullName,
    String? hometown,
    String? dutyCity,
    String? unitName,
    DateTime? deliveryDate,
    DateTime? dischargeDate,
    String? shortNote,
  }) {
    return SoldierProfile(
      fullName: fullName ?? this.fullName,
      hometown: hometown ?? this.hometown,
      dutyCity: dutyCity ?? this.dutyCity,
      unitName: unitName ?? this.unitName,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      dischargeDate: dischargeDate ?? this.dischargeDate,
      shortNote: shortNote ?? this.shortNote,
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
    };
  }

  factory SoldierProfile.fromJson(Map<String, dynamic> json) {
    return SoldierProfile(
      fullName: json['fullName'] as String? ?? '',
      hometown: json['hometown'] as String? ?? '',
      dutyCity: json['dutyCity'] as String? ?? '',
      unitName: json['unitName'] as String? ?? '',
      deliveryDate:
          DateTime.tryParse(json['deliveryDate'] as String? ?? '') ??
          DateTime.now(),
      dischargeDate:
          DateTime.tryParse(json['dischargeDate'] as String? ?? '') ??
          DateTime.now(),
      shortNote: json['shortNote'] as String? ?? '',
    );
  }
}
