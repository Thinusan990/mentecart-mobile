import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthService {

  Future<dynamic> login({
    required String email,
    required String password,
  }) async {

    final response = await http.post(
      Uri.parse('http://192.168.1.9:5000/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Login failed');
    }
  }

  Future<dynamic> signup({
    required String name,
    required String email,
    required String password,
  }) async {

    final response = await http.post(
      Uri.parse('http://192.168.1.9:5000/auth/signup'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {

      return data;

    } else {

      throw Exception(
        data['message'] ?? 'Signup failed',
      );
    }
  }
}