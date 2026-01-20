class WoodTransaction {
  final String id;
  final String transactionCode;
  final String type; // IN / OUT / DAMAGE
  final int qty;
  final int stockBefore;
  final int stockAfter;
  final String? note;

  // info wood (hasil populate)
  final String woodName;
  final String woodCode;
  final String woodUnit;

  final DateTime createdAt;

  WoodTransaction({
    required this.id,
    required this.transactionCode,
    required this.type,
    required this.qty,
    required this.stockBefore,
    required this.stockAfter,
    required this.woodName,
    required this.woodCode,
    required this.woodUnit,
    required this.createdAt,
    this.note,
  });

  factory WoodTransaction.fromJson(Map<String, dynamic> json) {
    final wood = json["wood"] ?? {};
    return WoodTransaction(
      id: json["_id"] ?? "",
      transactionCode: json["transactionCode"] ?? "",
      type: json["type"] ?? "",
      qty: (json["qty"] ?? 0) as int,
      stockBefore: (json["stockBefore"] ?? 0) as int,
      stockAfter: (json["stockAfter"] ?? 0) as int,
      note: json["note"],
      woodName: wood["name"] ?? "",
      woodCode: wood["code"] ?? "",
      woodUnit: wood["unit"] ?? "",
      createdAt: DateTime.tryParse(json["createdAt"] ?? "") ?? DateTime.now(),
    );
  }
}

class WoodReceipt {
  final String transactionCode;
  final DateTime date;
  final String wood;
  final String woodCode; // Tambahkan ini
  final String unit;     // Tambahkan ini
  final String type;
  final int qty;
  final int stockBefore;
  final int stockAfter;
  final String? note;

  WoodReceipt({
    required this.transactionCode,
    required this.date,
    required this.wood,
    required this.woodCode,
    required this.unit,
    required this.type,
    required this.qty,
    required this.stockBefore,
    required this.stockAfter,
    this.note,
  });

  factory WoodReceipt.fromJson(Map<String, dynamic> json) {
    return WoodReceipt(
      transactionCode: json["transactionCode"] ?? "",
      date: DateTime.tryParse(json["date"] ?? "") ?? DateTime.now(),
      wood: json["wood"] ?? "",
      woodCode: json["woodCode"] ?? "",
      unit: json["unit"] ?? "",
      type: json["type"] ?? "",
      qty: (json["qty"] ?? 0) as int,
      stockBefore: (json["stockBefore"] ?? 0) as int,
      stockAfter: (json["stockAfter"] ?? 0) as int,
      note: json["note"],
    );
  }
}
