
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  static const Duration requestTimeout = Duration(seconds: 30);

  static const String _tokenKey = 'access_token';

  // Kunin ang saved token.
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // I-save ang login token.
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Alisin ang token kapag nag-logout.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Headers para sa authenticated requests.
  static Future<Map<String, String>> _headers() async {
    final token = await getToken();

    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  // Admin login.
  static Future<dynamic> login(
    String email,
    String password,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(requestTimeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final token = data['access_token'];

      if (token == null || token.toString().isEmpty) {
        throw Exception('Login failed: No access token received.');
      }

      await saveToken(token.toString());

      return data;
    }

    throw Exception('Login failed: ${response.statusCode} - ${response.body}');
  }


  // Register a new account.
  static Future<dynamic> register(
    String email,
    String password,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/auth/register'),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(requestTimeout);

    if (response.statusCode == 201) {
      return handleResponse(response);
    }

    throw Exception(
      'Registration failed: ${response.statusCode} - ${response.body}',
    );
  }


  // I-process ang API response.
  static dynamic handleResponse(http.Response response) {
    if (response.body.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(response.body);
    } catch (_) {
      return response.body;
    }
  }

  // Kumuha ng data.
  static Future<dynamic> getData(String endpoint) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl$endpoint'),
          headers: await _headers(),
        )
        .timeout(requestTimeout);

    if (response.statusCode == 200) {
      return handleResponse(response);
    }

    throw Exception(
      'Failed to load data: ${response.statusCode} - ${response.body}',
    );
  }

  // Mag-save ng bagong record.
  static Future<dynamic> postData(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl$endpoint'),
          headers: await _headers(),
          body: jsonEncode(data),
        )
        .timeout(requestTimeout);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return handleResponse(response);
    }

    throw Exception(
      'Failed to save data: ${response.statusCode} - ${response.body}',
    );
  }

  // Mag-update ng existing record.
  static Future<dynamic> putData(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl$endpoint'),
          headers: await _headers(),
          body: jsonEncode(data),
        )
        .timeout(requestTimeout);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return handleResponse(response);
    }

    throw Exception(
      'Failed to update data: ${response.statusCode} - ${response.body}',
    );
  }

  // Mag-delete ng existing record.
  static Future<dynamic> deleteData(String endpoint) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl$endpoint'),
          headers: await _headers(),
        )
        .timeout(requestTimeout);

    if (response.statusCode == 200 ||
        response.statusCode == 202 ||
        response.statusCode == 204) {
      return handleResponse(response);
    }

    throw Exception(
      'Failed to delete data: ${response.statusCode} - ${response.body}',
    );
  }
}
