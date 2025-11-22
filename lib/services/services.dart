// lib/services/product_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ecommerce/model/ModelProduct.dart';
class ProductService {
  final String baseUrl = 'http://192.168.1.13:3000/products';

  Future<List<ModelProduct>> getProducts() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => ModelProduct.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }

  Future<ModelProduct> getProductDetail(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      return ModelProduct.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Product not found');
    }
  }
}