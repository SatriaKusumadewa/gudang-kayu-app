import 'package:http/http.dart' as http;
import 'token_storage.dart';

class HttpClient {
  static Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.getToken();
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  static Future<http.Response> get(Uri url) async {
    return http.get(url, headers: await _headers());
  }

  static Future<http.Response> post(Uri url, {Object? body}) async {
    return http.post(
      url,
      headers: await _headers(),
      body: body,
    );
  }
}
