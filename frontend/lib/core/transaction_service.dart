import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'token_storage.dart';

class TransactionService {
  static Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.getToken();
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  static Future<bool> woodIn({required String code, required int qty, String? note}) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConfig.woodIn),
        headers: await _headers(),
        body: jsonEncode({"code": code, "qty": qty, "note": note}),
      );
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  static Future<bool> woodOut({required String code, required int qty, String? note}) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConfig.woodOut),
        headers: await _headers(),
        body: jsonEncode({"code": code, "qty": qty, "note": note}),
      );
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  static Future<bool> woodDamage({required String code, required int qty, required String note}) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConfig.woodDamage),
        headers: await _headers(),
        body: jsonEncode({"code": code, "qty": qty, "note": note}),
      );
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  // ✅ LOGIKA BARU: STOCK OPNAME
  // Membandingkan stok fisik vs aplikasi
  static Future<bool> woodAdjustment({
    required String code,
    required int currentStock,
    required int actualStock,
  }) async {
    final diff = actualStock - currentStock;
    if (diff == 0) return true; 

    if (diff > 0) {
      // Fisik lebih banyak -> Input Masuk
      return await woodIn(code: code, qty: diff, note: "Opname: Penyesuaian +$diff");
    } else {
      // Fisik lebih sedikit -> Input Keluar
      return await woodOut(code: code, qty: diff.abs(), note: "Opname: Penyesuaian $diff");
    }
  }
}