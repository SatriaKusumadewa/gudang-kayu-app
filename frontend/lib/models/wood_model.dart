// class Wood {
//   final String id;
//   final String code;
//   final String name;
//   final String type;
//   final String unit;
//   final int stock;
//   final int damagedStock;

//   Wood({
//     required this.id,
//     required this.code,
//     required this.name,
//     required this.type,
//     required this.unit,
//     required this.stock,
//     required this.damagedStock,
//   });

//   factory Wood.fromJson(Map<String, dynamic> json) {
//     return Wood(
//       id: json['_id'],
//       code: json['code'],
//       name: json['name'],
//       type: json['type'],
//       unit: json['unit'],
//       stock: json['stock'],
//       damagedStock: json['damagedStock'] ?? 0,
//     );
//   }
// }


class Wood {
  final String id;
  final String code;
  final String name;
  final String type;
  final String unit;
  final int stock;
  final int damagedStock;

  // ✅ tambahan ringkasan transaksi
  final int totalIn;
  final int totalOut;
  final int totalDamage;

  Wood({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.unit,
    required this.stock,
    required this.damagedStock,
    this.totalIn = 0,
    this.totalOut = 0,
    this.totalDamage = 0,
  });

  factory Wood.fromJson(Map<String, dynamic> json) {
    return Wood(
      id: json['_id'] ?? json['woodId'] ?? "", // aman jika dari summary
      code: json['code'] ?? "",
      name: json['name'] ?? "",
      type: json['type'] ?? "",
      unit: json['unit'] ?? "",
      stock: (json['stock'] ?? 0) as int,
      damagedStock: (json['damagedStock'] ?? 0) as int,

      // ✅ ambil dari endpoint /wood-summary
      totalIn: (json['totalIn'] ?? 0) as int,
      totalOut: (json['totalOut'] ?? 0) as int,
      totalDamage: (json['totalDamage'] ?? 0) as int,
    );
  }
}
