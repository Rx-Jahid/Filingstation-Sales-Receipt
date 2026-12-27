class ShiftModel {
  final String id;
  final String name;
  final String startTime;
  final String endTime;
  final String cashierName;

  const ShiftModel({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.cashierName = '',
  });

  String get timeRange => '$startTime - $endTime';

  ShiftModel copyWith({
    String? id,
    String? name,
    String? startTime,
    String? endTime,
    String? cashierName,
  }) {
    return ShiftModel(
      id: id ?? this.id,
      name: name ?? this.name,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      cashierName: cashierName ?? this.cashierName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'startTime': startTime,
      'endTime': endTime,
      'cashierName': cashierName,
    };
  }

  factory ShiftModel.fromMap(Map<String, dynamic> map) {
    return ShiftModel(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      startTime: (map['startTime'] ?? '').toString(),
      endTime: (map['endTime'] ?? '').toString(),
      cashierName: (map['cashierName'] ?? '').toString(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShiftModel &&
        other.id == id &&
        other.name == name &&
        other.startTime == startTime &&
        other.endTime == endTime &&
        other.cashierName == cashierName;
  }

  @override
  int get hashCode => Object.hash(id, name, startTime, endTime, cashierName);
}
