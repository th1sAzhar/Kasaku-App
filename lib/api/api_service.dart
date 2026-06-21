import 'dart:convert';
import 'package:http/http.dart' as http;

const String baseUrl = ''; // Ganti dengan IP VPS Anda

// Fungsi untuk membuat user baru dan mengembalikan hasil dari server
Future<Map<String, dynamic>> createUser(String nama, String email, String password, String phone) async {
  final url = Uri.parse('$baseUrl/create_user.php');  // URL endpoint API PHP

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'nama': nama,
        'email': email,
        'password': password,
        'phone': phone,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);  // Mengembalikan data dari server
    } else {
      print('Failed to create user. Error: ${response.body}');
      return {'status': 'error', 'message': 'Failed to create user'};
    }
  } catch (e) {
    print('Error: $e');
    return {'status': 'error', 'message': e.toString()};
  }
}

Future<Map<String, dynamic>> loginUser(String email, String password) async {
  final url = Uri.parse('$baseUrl/login.php');
  
  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      print('Failed to login. Error: ${response.body}');
      return {'status': 'error', 'message': 'Failed to login'};
    }
  } catch (e) {
    print('Error: $e');
    return {'status': 'error', 'message': e.toString()};
  }
}
