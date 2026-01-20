import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class AuthService {
  static Future<bool> login(String username, String password) async {
    final res = await http.post(
      Uri.parse(ApiConfig.login),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "password": password,
      }),
    );

    if (res.statusCode != 200) return false;

    final data = jsonDecode(res.body);
    if (data["token"] == null) return false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", data["token"]);

    final role = data["role"] ?? "petugas";
    await prefs.setString("role", role);

    return true;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  static Future<String> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("role") ?? "petugas";
  }

  static Future<bool> isAdmin() async {
    return (await getRole()) == "admin";
  }

  static Future<bool> isLoggedIn() async {
    return (await getToken()) != null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
