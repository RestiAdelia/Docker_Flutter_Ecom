import 'package:flutter/material.dart';
import 'package:ecommerce/model/ModelProduct.dart';
import 'package:ecommerce/model/ModelCart.dart';

// --- Dekorasi Warna/Gaya (Menggunakan Tema Cokelat) ---
const Color primaryColor = Color(0xFF5D4037); // Brown (Cokelat Gelap/Kopi)
const Color accentColor = Color(0xFFFDD835); // Yellow Aksen (Emas/Kuning Mustard)
const Color backgroundColor = Colors.white; 
const Color removeColor = Color(0xFFB71C1C); // Merah Tua

class CartDetailPage extends StatelessWidget {
  final ModelProduct product;

  const CartDetailPage({super.key, required this.product});

  // Fungsi untuk menghapus item
  void _removeFromCart(BuildContext context) {
    Cart.removeFromCart(product);
    // Kembali ke halaman sebelumnya (CartListPage)
    Navigator.pop(context); 
    
    // Tampilkan SnackBar di halaman sebelumnya (biasanya di CartListPage)
    // Jika Anda ingin memastikan SnackBar tampil, Anda harus memicu setState pada CartListPage.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name ?? 'Item'} telah dihapus.'),
        backgroundColor: removeColor,
        duration: const Duration(milliseconds: 1500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Asumsi: Kita hanya menampilkan detail satu item.
    final itemPrice = product.price ?? 0.0;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Detail Item Keranjang',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Bagian Gambar Produk ---
            Container(
              height: 300,
              color: Colors.brown[50], // Latar belakang ringan untuk gambar
              child: product.image != null && product.image!.isNotEmpty
                  ? Image.network(
                      product.image!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                          child: Icon(Icons.image_not_supported, size: 80, color: primaryColor.withOpacity(0.5))),
                    )
                  : Center(
                      child: Icon(Icons.shopping_bag, size: 80, color: primaryColor.withOpacity(0.5)),
                    ),
            ),

            // --- Bagian Detail Informasi ---
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name ?? 'Nama Produk Tidak Tersedia',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Detail Harga
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Harga Item:',
                        style: TextStyle(fontSize: 18, color: Colors.black54),
                      ),
                      Text(
                        '\$${itemPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: accentColor),
                      ),
                    ],
                  ),
                  
                  const Divider(height: 30, color: Colors.black12),

                  // Deskripsi (Dummy/Placeholder, tambahkan deskripsi jika ada di ModelProduct)
                  const Text(
                    'Deskripsi Produk:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
                  ),
                 Text(
                    product.Description ?? 'Tidak ada deskripsi.',
                  ),
                                    
                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _removeFromCart(context),
                      icon: const Icon(Icons.delete_forever, size: 24),
                      label: const Text(
                        'HAPUS DARI KERANJANG',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: removeColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}