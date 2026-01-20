import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/wood_model.dart';
import 'api_config.dart';
import '../models/wood_transaction_model.dart';
import '../models/profile_model.dart';

class ApiService {
  // ================= HEADER =================
  // static Future<Map<String, String>> _headers() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final token = prefs.getString("token");

  //   return {
  //     "Content-Type": "application/json",
  //     if (token != null) "Authorization": "Bearer $token",
  //   };
  // }

  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    // LOG UNTUK DEBUG: Hapus jika sudah berhasil
    debugPrint("HEADER TOKEN: $token");

    return {
      "Content-Type": "application/json",
      // Pastikan ada spasi setelah 'Bearer '
      if (token != null) "Authorization": "Bearer $token",
    };
  }

 static Future<List<Wood>> getWoodSummary() async {
  final res = await http.get(
    Uri.parse(ApiConfig.woodSummary),
    headers: await _headers(),
  );

  if (res.statusCode != 200) return [];

  final body = jsonDecode(res.body);
  final List data = body["data"] ?? [];
  return data.map((e) => Wood.fromJson(e)).toList();
}

// ================= HISTORY TRANSAKSI =================
// static Future<List<WoodTransaction>> getWoodTransactions() async {
//   final res = await http.get(
//     Uri.parse(ApiConfig.woodTransactions),
//     headers: await _headers(),
//   );

//   if (res.statusCode != 200) return [];

//   final body = jsonDecode(res.body);
//   final List data = body["data"] ?? [];
//   return data.map((e) => WoodTransaction.fromJson(e)).toList();
// }

// ================= HISTORY TRANSAKSI (OPTIONAL FILTER) =================
static Future<List<WoodTransaction>> getWoodTransactions({String? code}) async {
  final uri = code == null
      ? Uri.parse(ApiConfig.woodTransactions)
      : Uri.parse("${ApiConfig.woodTransactions}?code=$code");

  final res = await http.get(uri, headers: await _headers());
  if (res.statusCode != 200) return [];

  final body = jsonDecode(res.body);
  final List data = body["data"] ?? [];
  return data.map((e) => WoodTransaction.fromJson(e)).toList();
}

// ================= KWITANSI =================
static Future<WoodReceipt?> getWoodReceipt(String transactionCode) async {
  final res = await http.get(
    Uri.parse("${ApiConfig.woodTransactions}/$transactionCode"),
    headers: await _headers(),
  );

  if (res.statusCode != 200) return null;

  final body = jsonDecode(res.body);
  return WoodReceipt.fromJson(body["receipt"]);
}


  // ================= GET WOODS =================
  static Future<List<Wood>> getWoods() async {
    final res = await http.get(
      Uri.parse(ApiConfig.wood),
      headers: await _headers(),
    );

    final json = jsonDecode(res.body);
    final List list = json["data"];

    return list.map((e) => Wood.fromJson(e)).toList();
  }

  // ================= CREATE WOOD =================
  static Future<bool> createWood({
    required String code,
    required String name,
    required String type,
    required String unit,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConfig.wood),
      headers: await _headers(),
      body: jsonEncode({
        "code": code,
        "name": name,
        "type": type,
        "unit": unit,
      }),
    );

    return res.statusCode == 201 || res.statusCode == 200;
  }

  // ================= UPDATE WOOD =================
  static Future<bool> updateWood({
    required String id,
    required String code,
    required String name,
    required String type,
    required String unit,
  }) async {
    final res = await http.put(
      Uri.parse("${ApiConfig.wood}/$id"),
      headers: await _headers(),
      body: jsonEncode({
        "code": code,
        "name": name,
        "type": type,
        "unit": unit,
      }),
    );

    return res.statusCode == 200;
  }

  // ================= DELETE WOOD =================
  static Future<bool> deleteWood(String id) async {
    final res = await http.delete(
      Uri.parse("${ApiConfig.wood}/$id"),
      headers: await _headers(),
    );

    return res.statusCode == 200;
  }

  // ================= PROFILE =================
static Future<Profile?> getProfile() async {
  final res = await http.get(
    Uri.parse(ApiConfig.profile),
    headers: await _headers(),
  );

  if (res.statusCode != 200) return null;

  final body = jsonDecode(res.body);
  final data = body["data"];
  if (data == null) return null;

  return Profile.fromJson(data);
}

// ================= CHANGE PASSWORD =================
static Future<bool> changePassword({
  required String oldPassword,
  required String newPassword,
}) async {
  final res = await http.put(
    Uri.parse(ApiConfig.changePass),
    headers: await _headers(),
    body: jsonEncode({
      "oldPassword": oldPassword,
      "newPassword": newPassword,
    }),
  );

  return res.statusCode == 200;
}


  // ================= REGISTER USER (ADMIN) =================
  static Future<bool> registerUser({
    required String username,
    required String password,
    required String role,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConfig.register), // ✅ FIX
      headers: await _headers(),
      body: jsonEncode({
        "username": username,
        "password": password,
        "role": role,
      }),
    );

    return res.statusCode == 201 || res.statusCode == 200;
  }

// ================= USER CRUD =================

static Future<List<dynamic>> getUsers() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConfig.users),
        headers: await _headers(),
      ).timeout(const Duration(seconds: 10));

      print("LOG: GET USERS STATUS => ${res.statusCode}");

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map && decoded["data"] != null) return decoded["data"];
        if (decoded is List) return decoded;
        return [];
      } 
      
      if (res.statusCode == 401) {
        debugPrint("Sesi habis, silakan login ulang.");
        // Anda bisa menambahkan logika navigasi ke LoginPage di sini jika perlu
        return [];
      }

      debugPrint("Server Error: ${res.body}");
      return [];
    } catch (e) {
      debugPrint("Exception: $e");
      return []; 
    }
  }
static Future<bool> updateUser({
  required String id,
  required String username,
  required String role,
}) async {
  final res = await http.put(
    Uri.parse("${ApiConfig.users}/$id"),
    headers: await _headers(),
    body: jsonEncode({
      "username": username,
      "role": role,
    }),
  );

  return res.statusCode == 200;
}

static Future<bool> deleteUser(String id) async {
  final res = await http.delete(
    Uri.parse("${ApiConfig.users}/$id"),
    headers: await _headers(),
  );

  return res.statusCode == 200;
}


  // ================= TRANSAKSI =================
  static Future<bool> woodIn({
    required String code,
    required int qty,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConfig.woodIn),
      headers: await _headers(),
      body: jsonEncode({
        "code": code,
        "qty": qty,
      }),
    );

    return res.statusCode == 200;
  }

  static Future<bool> woodOut({
    required String code,
    required int qty,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConfig.woodOut),
      headers: await _headers(),
      body: jsonEncode({
        "code": code,
        "qty": qty,
      }),
    );

    return res.statusCode == 200;
  }

  static Future<bool> woodDamage({
    required String code,
    required int qty,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConfig.woodDamage),
      headers: await _headers(),
      body: jsonEncode({
        "code": code,
        "qty": qty,
      }),
    );

    return res.statusCode == 200;
  }
}


