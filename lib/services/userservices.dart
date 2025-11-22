// File: lib/services/UserService.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ecommerce/model/ModelUser.dart'; 

class UserService {
 
  final String baseUrl = 'http://192.168.1.13:4000/users'; 
  final String rolesUrl = 'http://192.168.1.13:4000/roles'; 

  // 1. LIST USER (GET /users)
  Future<List<ModelUser>> getUsers() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data
          .map((json) => ModelUser.fromJson(json as Map<String, dynamic>))
          .toList();
          
    } else {
      throw Exception('Gagal memuat pengguna. Status code: ${response.statusCode}');
    }
  }

  // 2. DETAIL USER (GET /users/:id) - Opsional, digunakan untuk DetailPage
  Future<ModelUser> getUserDetail(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return ModelUser.fromJson(data);
    } else {
      throw Exception('Gagal memuat detail pengguna. Status code: ${response.statusCode}');
    }
  }
  
  // 3. TAMBAH USER (POST /users)
  Future<ModelUser> addUser(String name, String email, String role) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': name,
        'email': email,
        'role': role,
      }),
    );

    if (response.statusCode == 201) {
      final Map<String, dynamic> data = json.decode(response.body);
      return ModelUser.fromJson(data);
    } else {
      String errorMsg = 'Gagal menambahkan pengguna. Status code: ${response.statusCode}';
      try {
        final errorBody = json.decode(response.body);
        if (errorBody['message'] != null) {
          errorMsg = errorBody['message'];
        }
      } catch (_) {
        // Abaikan
      }
      throw Exception(errorMsg);
    }
  }
  
  // 4. GET AVAILABLE ROLES (Non-Dummy)
  Future<List<String>> getAvailableRoles() async {
    try {
      final response = await http.get(Uri.parse(rolesUrl));

      if (response.statusCode == 200) {
        // Asumsi API mengembalikan JSON array of strings: ["customer", "seller", "admin"]
        final List<dynamic> data = json.decode(response.body);
        return data.cast<String>();
      } else {
        throw Exception('Gagal memuat daftar role. Status code: ${response.statusCode}');
      }
    } catch (e) {
      
        print('Error mengambil roles dari API: $e. Menggunakan roles default.');
        return ['customer', 'seller', 'admin']; 
    }
  }
}