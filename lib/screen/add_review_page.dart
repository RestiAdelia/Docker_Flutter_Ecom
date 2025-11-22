
import 'package:flutter/material.dart';
import 'package:ecommerce/services/reviewservices.dart'; 

// Konstanta Gaya
const Color primaryColor = Color(0xFF5D4037); 
const Color accentColor = Color(0xFFFDD835);

class AddReviewScreen extends StatefulWidget {
  final int? productId; 
  const AddReviewScreen({super.key, this.productId}); 

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final _reviewController = TextEditingController();
  
  // Opsi Product ID yang tersedia untuk Dropdown
  final List<int> _productOptions = [101, 102, 103];
  
  // State untuk menyimpan nilai Product ID yang dipilih dari Dropdown
  int? _selectedProductId; 

  int _currentRating = 5; 
  bool _isLoading = false;
  final ReviewService reviewService = ReviewService();

  @override
  void initState() {
    super.initState();
    // Jika productId dikirim, inisialisasi _selectedProductId dengan nilai tersebut
    if (widget.productId != null) {
      _selectedProductId = widget.productId;
    }
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  void _submitReview() async {
    final int? finalProductId = widget.productId ?? _selectedProductId;
    
    // 2. Validasi ID Produk dan Review
    if (finalProductId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID Produk harus dipilih!'), backgroundColor: Colors.red),
      );
      return;
    }
    
    if (_reviewController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review tidak boleh kosong!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 3. Kirim Review menggunakan finalProductId
      await reviewService.addReview(
        finalProductId, 
        _reviewController.text,
        _currentRating,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review berhasil ditambahkan!'), backgroundColor: Colors.green),
      );
      
      Navigator.pop(context, true); 

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim review: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Review', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dropdown Product ID (HANYA TAMPIL jika ID tidak dikirim dari ReviewScreen)
            if (widget.productId == null) ...[
              const Text(
                'Pilih ID Produk:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
              ),
              const SizedBox(height: 8),
              
              // DropdownButtonFormField untuk Product ID
              DropdownButtonFormField<int>(
                value: _selectedProductId, // Nilai yang dipilih
                decoration: InputDecoration(
                  hintText: 'Pilih ID Produk',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: primaryColor, width: 2),
                  ),
                ),
                isExpanded: true, // Membuat dropdown selebar parent
                items: _productOptions.map((int id) {
                  return DropdownMenuItem<int>(
                    value: id,
                    child: Text(id.toString()),
                  );
                }).toList(),
                onChanged: (int? newValue) {
                  setState(() {
                    _selectedProductId = newValue;
                  });
                },
              ),
              const SizedBox(height: 20),
            ],
            
            // Rating 
            const Text(
              'Berikan Rating Anda:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _currentRating ? Icons.star : Icons.star_border,
                    color: accentColor,
                    size: 36,
                  ),
                  onPressed: () {
                    setState(() {
                      _currentRating = index + 1;
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 20),
            
            // Review Text Field
            const Text(
              'Tulis Review Anda:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _reviewController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Tuliskan pengalaman Anda di sini...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: primaryColor, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 30),
            
            // Tombol Submit
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Kirim Review',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}