import 'package:flutter/material.dart';
import 'package:ecommerce/services/services.dart';
import 'package:ecommerce/model/ModelProduct.dart';
import 'package:ecommerce/model/ModelCart.dart';
import 'package:ecommerce/screen/list_cart.dart';
import 'package:ecommerce/screen/detail_page.dart';
import 'package:ecommerce/screen/review_page.dart';

import 'package:ecommerce/screen/list_user_page.dart';

// --- GAYA KONSTANTA ---
const Color primaryColor = Color(0xFF5D4037); // Coklat Gelap
const Color accentColor = Color(0xFFFDD835); // Kuning Emas
const Color cardBackgroundColor = Color(0xFFFAF0E6); // Hampir Putih Pucat
const TextStyle priceStyle = TextStyle(
  color: primaryColor,
  fontWeight: FontWeight.w900, // Ditebalkan
  fontSize: 17,
);

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<ModelProduct>> futureProducts;
  final ProductService productService = ProductService();

  @override
  void initState() {
    super.initState();
    futureProducts = productService.getProducts();
  }

  String _formatPrice(dynamic price) {
    double value = double.tryParse(price.toString() ?? '0') ?? 0.0;
    return 'Rp ${value.toStringAsFixed(0)}'; 
  }

  void _addToCart(ModelProduct product) {
    Cart.addToCart(product);
    setState(() {}); 

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name ?? 'Item'} ditambahkan ke Keranjang!'),
        backgroundColor: primaryColor,
        duration: const Duration(milliseconds: 1000),
      ),
    );
  }

  void _navigateToCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CartListPage()),
    ).then((_) => setState(() {}));
  }

  // FUNGSI NAVIGASI USER LIST
  void _navigateToUserList() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ListUserPage()), 
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cardBackgroundColor,
      // --- APP BAR MODERN ---
      appBar: AppBar(
        title: const Text(
          'Brown Store',
          style: TextStyle(
            fontWeight: FontWeight.w800, 
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        backgroundColor: primaryColor,
        elevation: 8, 
        actions: [
          // HANYA TOMBOL KERANJANG DI APPBAR
          IconButton(
            icon: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.shopping_cart, color: Colors.white, size: 26),
                if (Cart.totalItems > 0)
                  Positioned(
                    top: 5,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: primaryColor, width: 1.5),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        Cart.totalItems.toString(),
                        style: const TextStyle(
                          color: primaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
              ],
            ),
            onPressed: _navigateToCart,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<ModelProduct>>(
        future: futureProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: primaryColor));
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                '❌ Gagal memuat produk: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: primaryColor, fontSize: 16),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sentiment_dissatisfied,
                      size: 60, color: primaryColor.withOpacity(0.6)),
                  const SizedBox(height: 10),
                  const Text('Tidak ada produk ditemukan', style: TextStyle(color: primaryColor)),
                ],
              ),
            );
          }

          final products = snapshot.data!;
          return Column(
            children: [
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.60, 
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return _ProductGridItem(
                      product: product,
                      formatPrice: _formatPrice, 
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DetailPage(productId: product.id),
                          ),
                        ).then((_) => setState(() {}));
                      },
                      onAddToCart: _addToCart,
                    );
                  },
                ),
              ),
              // --- KEDUA TOMBOL SEJAJAR DI BAGIAN BAWAH ---
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), 
                child: Row(
                  children: [
                    // TOMBOL 1: LIST USER
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(55),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 5,
                        ),
                        icon: const Icon(Icons.people_alt, size: 24),
                        label: const Text(
                          "List User",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        onPressed: _navigateToUserList, // Navigasi ke List User
                      ),
                    ),
                    const SizedBox(width: 12), // Jarak antara tombol
                    // TOMBOL 2: LIHAT REVIEW PELANGGAN
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: primaryColor,
                          minimumSize: const Size.fromHeight(55),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 5,
                        ),
                        icon: const Icon(Icons.reviews_rounded, size: 24),
                        label: const Text(
                          "Review", // Teks disingkat agar muat
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ReviewScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// =========================================================
//           WIDGET ITEM GRID (REFACTOR)
// =========================================================

class _ProductGridItem extends StatelessWidget {
  final ModelProduct product;
  final VoidCallback onTap;
  final Function(ModelProduct) onAddToCart;
  final Function(dynamic) formatPrice; 

  const _ProductGridItem({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
    required this.formatPrice,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: cardBackgroundColor,
        elevation: 6, 
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), 
          side: const BorderSide(color: primaryColor, width: 0.5), 
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Gambar Produk ---
            Expanded(
              flex: 4,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      product.image ?? "https://via.placeholder.com/300x400.png?text=No+Image",
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: const Center(child: Icon(Icons.image_not_supported, size: 40, color: Colors.grey)),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            // --- Detail Produk ---
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product.name ?? "Produk Tanpa Nama",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatPrice(product.price),
                      style: priceStyle,
                    ),
                    // --- Tombol Add to Cart Modern ---
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                      child: SizedBox(
                        height: 35,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () => onAddToCart(product),
                          icon: const Icon(Icons.add_shopping_cart, size: 18),
                          label: const Text(
                            "",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}