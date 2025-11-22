import 'dart:convert';
import 'package:http/http.dart' as http;

class ReviewService {
  // Ganti dengan alamat IP server Flask Anda
  final String baseUrl = "http://192.168.1.13:5002"; 
  // Contoh untuk emulator Android: final String baseUrl = "http://10.0.2.2:5002";

  // 1. MENDAPATKAN SEMUA REVIEW (GET)
  Future<List<dynamic>> getAllReviews() async {
    final response = await http.get(Uri.parse("$baseUrl/reviews"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load all reviews");
    }
  }

  // 2. MENDAPATKAN REVIEW BERDASARKAN ID (GET)
  Future<Map<String, dynamic>> getReviewById(int id) async {
    final response = await http.get(Uri.parse("$baseUrl/reviews/$id"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      // 404 Not Found
      throw Exception("Review with ID $id not found");
    }
  }

  // 3. MENDAPATKAN REVIEW BERDASARKAN ID PRODUK (GET)
  Future<List<dynamic>> getReviewsByProduct(int productId) async {
    final response = await http.get(Uri.parse("$baseUrl/reviews/product/$productId"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      // 404 atau 200 dengan list kosong (tergantung implementasi backend)
      // Kita asumsikan 200 OK jika berhasil, atau throw Exception jika benar-benar gagal
      if (response.statusCode == 404) {
         return []; // Mengembalikan list kosong jika tidak ditemukan
      }
      throw Exception("Failed to load reviews for product ID $productId");
    }
  }

  // 4. MENAMBAH REVIEW BARU (POST)
  Future<Map<String, dynamic>> addReview(int productId, String review, int rating) async {
    final response = await http.post(
      Uri.parse("$baseUrl/reviews"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "product_id": productId,
        "review": review,
        "rating": rating,
      }),
    );
    // Status 201 Created adalah yang ideal untuk POST
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to add review. Status code: ${response.statusCode}, Body: ${response.body}");
    }
  }

  
}