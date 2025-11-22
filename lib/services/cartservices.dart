import 'dart:convert';
import 'package:http/http.dart' as http;

// 🚨 ASUMSI: Item yang dikembalikan API memiliki properti 'id', 'price', dan 'quantity'

class CartService {
  // Gunakan variabel final untuk base URL
  final String baseUrl = 'http://192.168.1.13:8000/carts'; 

  // Variabel internal untuk menyimpan item keranjang (State Management)
  static final List<dynamic> _cartItems = []; 

  // --- GETTERS (Akses State) ---
  
  List<dynamic> get cartItems => _cartItems;

  // FUNGSI PERHITUNGAN TOTAL YANG BENAR
  double get totalPrice {
    double total = 0.0;
    for (var item in _cartItems) {
      // Pastikan item memiliki properti price dan quantity
      // Kita asumsikan properti ini ada atau bisa diakses dengan aman
      final price = item.price ?? item['price'] ?? 0.0; 
      final quantity = item.quantity ?? item['quantity'] ?? 1;
      total += (price * quantity); 
    }
    return total;
  }

  // --- API METHODS ---

  // 1. Mengambil data Cart dari server (GET)
  Future<List<dynamic>> getCart() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> items = data['items'] ?? []; 
        
        // PENTING: Perbarui state lokal dengan data dari server
        _cartItems.clear();
        _cartItems.addAll(items);
        
        return _cartItems;
      } else {
        throw Exception('Failed to load cart. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching cart: $e');
      throw Exception('Failed to connect or process cart data.');
    }
  }

  // 2. Mengambil Detail Item Cart dari server (GET by ID)
  Future<dynamic> getCartDetail(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Cart item not found or failed to fetch detail.');
    }
  }

  // 3. Menghapus Item Cart di server (DELETE)
  Future<void> deleteCart(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      // PENTING: Hapus item dari state lokal setelah berhasil dihapus di server
      _cartItems.removeWhere((item) => item['id'] == id); 
    } else {
      throw Exception('Failed to delete cart item. Status: ${response.statusCode}');
    }
  }
  
  // 4. Memperbarui Kuantitas Item di server (PUT/PATCH)
  Future<void> updateCartItemQuantity(dynamic item, int newQuantity) async {
    final itemId = item.id ?? item['id'];
    
    // Asumsi API Anda menerima PATCH/PUT ke endpoint detail
    final response = await http.patch(
      Uri.parse('$baseUrl/$itemId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'quantity': newQuantity}),
    );

    if (response.statusCode == 200) {
      // PENTING: Perbarui kuantitas di state lokal
      var existingItem = _cartItems.firstWhere(
          (i) => i.id == itemId || i['id'] == itemId,
          orElse: () => null);
      if (existingItem != null) {
        // Asumsi item adalah Map atau Anda harus mengubah properti objek Model
        existingItem['quantity'] = newQuantity; 
      }
    } else {
      throw Exception('Failed to update quantity. Status: ${response.statusCode}');
    }
  }
  
  // --- FUNGSI MANAJEMEN STATE (Lokal) ---

  // Fungsi yang dipanggil dari UI untuk memperbarui kuantitas (Harus memanggil API)
  void updateQuantity(dynamic item, int newQuantity) async {
     try {
       await updateCartItemQuantity(item, newQuantity);
       // Karena kita memanggil setState di UI (CartListPage) setelah ini, 
       // totalPrice akan dihitung ulang secara otomatis.
     } catch (e) {
       print('Error updating quantity in UI: $e');
       // Di sini Anda bisa menambahkan logika error handling untuk UI
     }
  }
  
  // Fungsi yang dipanggil dari UI untuk menghapus item (Harus memanggil API)
  void removeFromCart(dynamic item) async {
     final itemId = item.id ?? item['id'];
     try {
       await deleteCart(itemId);
     } catch (e) {
       print('Error removing from cart in UI: $e');
     }
  }
}