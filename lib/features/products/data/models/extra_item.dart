import 'package:flingstation2/core/constants/db_constants.dart';

class ExtraItem {
  final int? exid;
  final String name;
  final double price;

  const ExtraItem({
    this.exid,
    required this.name,
    required this.price,
  });

  ExtraItem copyWith({
    int? exid,
    String? name,
    double? price,
  }) {
    return ExtraItem(
      exid: exid ?? this.exid,
      name: name ?? this.name,
      price: price ?? this.price,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      DbConstants.colExName: name,
      DbConstants.colExPrice: price,
    };
    if (exid != null) {
      map[DbConstants.colExId] = exid;
    }
    return map;
  }

  factory ExtraItem.fromMap(Map<String, dynamic> map) {
    return ExtraItem(
      exid: map[DbConstants.colExId] as int?,
      name: (map[DbConstants.colExName] ?? '').toString(),
      price: ((map[DbConstants.colExPrice] ?? 0) as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExtraItem &&
        other.exid == exid &&
        other.name == name &&
        other.price == price;
  }

  @override
  int get hashCode => Object.hash(exid, name, price);
}
