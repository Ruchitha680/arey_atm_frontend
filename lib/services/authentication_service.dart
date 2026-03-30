import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class AuthService {
  final String sqlUrl = "http://localhost:4005/users";

  Future<bool> register(UserModel user) async {
    try {
      final response = await http.post(
        Uri.parse('$sqlUrl/register'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(user.toJson()), 
      );

      return response.statusCode == 201;
    } catch (error) {
      return false;
    }
  }

  Future<int?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$sqlUrl/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data['userId']; 
      }
      return null; 
    } catch (error) {
      return null;
    }
  }
}
