import 'package:flutter/material.dart';
import 'package:ecommerce/model/ModelCart.dart';
import 'package:ecommerce/screen/detail_cart_page.dart';

// --- Gaya Konstanta ---
const Color primaryColor = Color(0xFF5D4037); 
const Color accentColor = Color(0xFFFDD835); 
const Color cardBackgroundColor = Color(0xFFFAF0E6); 
const TextStyle totalStyle = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.bold,
  color: Colors.white,
);
const TextStyle priceStyle = TextStyle(
  fontWeight: FontWeight.bold,
  color: primaryColor,
);

class CartListPage extends StatefulWidget {
  const CartListPage({super.key});

  @override
  State<CartListPage> createState() => _CartListPageState();
}

class _CartListPageState extends State<CartListPage> {
  
  void _removeItem(dynamic item, String itemName) {
    setState(() {
      Cart.removeFromCart(item); 
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$itemName berhasil dihapus!'),
        backgroundColor: Colors.red[800],
        duration: const Duration(milliseconds: 1000),
      ),
    );
  }
  
  // Fungsi _updateQuantity dikosongkan karena perubahan kuantitas tidak diizinkan
  void _updateQuantity(dynamic item, int newQuantity) {
    if (newQuantity < 1) {
      _removeItem(item, item.name ?? 'Item');
      return;
    }
    setState(() {});
  }

  void _checkout() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Proses Checkout...'),
        backgroundColor: Colors.green,
        duration: Duration(milliseconds: 1500),
      ),
    );
  }
  
  void _navigateToDetail(dynamic item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartDetailPage(product: item),
      ),
    ).then((_) => setState(() {})); 
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = Cart.cartItems;
    final totalPrice = Cart.totalPrice;

    return Scaffold(
      backgroundColor: cardBackgroundColor, 
      appBar: AppBar(
        title: const Text(
          '🛒 Keranjang Belanja',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 1,
      ),
      body: cartItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 80, color: primaryColor.withOpacity(0.6)),
                  const SizedBox(height: 16),
                  const Text(
                    'Keranjang Anda masih kosong.',
                    style: TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 10, bottom: 80),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return _OrderSegmentTile(
                        item: item,
                        initialQuantity: 1, 
                        onRemove: () => _removeItem(item, item.name ?? 'Item'),
                        onTap: () => _navigateToDetail(item),
                        onQuantityChanged: (newQty) {
                          _updateQuantity(item, newQty);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: cartItems.isNotEmpty
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              margin: const EdgeInsets.only(bottom: 10, left: 16, right: 16),
              decoration: BoxDecoration(
                color: primaryColor, 
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Total Pembayaran', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(
                        '\$${totalPrice.toStringAsFixed(2)}',
                        style: totalStyle.copyWith(color: accentColor, fontSize: 24),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 45,
                    child: ElevatedButton.icon(
                      onPressed: _checkout,
                      icon: const Icon(Icons.send, size: 18),
                      label: const Text('CHECKOUT', style: TextStyle(fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

class _OrderSegmentTile extends StatefulWidget {
  final dynamic item;
  final VoidCallback onRemove;
  final VoidCallback onTap;
  final int initialQuantity;
  final Function(int) onQuantityChanged; 

  const _OrderSegmentTile({
    required this.item,
    required this.onRemove,
    required this.onTap,
    required this.initialQuantity,
    required this.onQuantityChanged,
  });

  @override
  State<_OrderSegmentTile> createState() => _OrderSegmentTileState();
}

class _OrderSegmentTileState extends State<_OrderSegmentTile> {
  
  @override
  Widget build(BuildContext context) {
    
    const int fixedQuantity = 1; 
    final subTotal = (widget.item.price ?? 0.0) * fixedQuantity;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Card(
        color: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gambar Produk
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: widget.item.image != null && widget.item.image!.isNotEmpty
                      ? Image.network(
                          widget.item.image!,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 80,
                          height: 80,
                          color: primaryColor.withOpacity(0.2),
                          child: Icon(Icons.shopping_bag, color: primaryColor.withOpacity(0.7)),
                        ),
                ),
                const SizedBox(width: 16),
                
                // Detail Produk & Harga
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.item.name ?? 'Nama Produk',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: primaryColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      // Tampilkan Harga Satuan
                      Text(
                        'Harga Satuan: \$${widget.item.price?.toStringAsFixed(2) ?? '0.00'}',
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      const SizedBox(height: 4),
                      // Tampilkan Kuantitas Tetap
                      const Text(
                        'Kuantitas: 1', 
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      const SizedBox(height: 4),
                      // Tampilkan Subtotal
                      Text(
                        'Subtotal: \$${subTotal.toStringAsFixed(2)}',
                        style: priceStyle.copyWith(fontSize: 16, color: accentColor),
                      ),
                    ],
                  ),
                ),
                
                // Kontrol Hapus
                Column(
                  mainAxisAlignment: MainAxisAlignment.start, 
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Tombol Hapus Kecil
                    SizedBox(
                      height: 30,
                      width: 30,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(Icons.delete_outline, color: primaryColor.withOpacity(0.5), size: 20),
                        onPressed: widget.onRemove,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}