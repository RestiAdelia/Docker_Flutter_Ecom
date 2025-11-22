// File: lib/screen/review_page.dart

import 'package:flutter/material.dart';
import 'package:ecommerce/model/ModelReview.dart'; 
import 'package:ecommerce/services/reviewservices.dart'; 
import 'package:ecommerce/screen/add_review_page.dart';

// Konstanta Gaya
const Color primaryColor = Color(0xFF5D4037); // Coklat Gelap
const Color accentColor = Color(0xFFFDD835); // Kuning Emas

class ReviewScreen extends StatefulWidget {
  final int? productId; 
  const ReviewScreen({super.key, this.productId});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late Future<List<ModelReview>> futureReviews = Future.value([]); 
  final ReviewService reviewService = ReviewService();

  @override
  void initState() {
    super.initState();
    _loadReviews(); 
  }

  void _loadReviews() {
    if (widget.productId != null) {
      futureReviews = reviewService
          .getReviewsByProduct(widget.productId!)
          .then((data) => data.map((item) => ModelReview.fromJson(item)).toList());
    } else {
      futureReviews = reviewService
          .getAllReviews()
          .then((data) => data.map((item) => ModelReview.fromJson(item)).toList());
    }
  }

  void _navigateToAddReview() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddReviewScreen(productId: widget.productId), 
      ),
    ).then((result) {
      if (result == true) {
        setState(() {
          _loadReviews();
        });
      }
    });
  }

  Widget _buildRatingStars(int rating) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          return Icon(
            index < rating ? Icons.star : Icons.star_border,
            color: accentColor,
            size: 18,
          );
        }),
      );
    }

  // FUNGSI UNTUK DETAIL POP-UP (Diperbarui)
  void _showReviewDetailDialog(ModelReview review) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.rate_review, color: primaryColor),
              SizedBox(width: 8),
              Text('Detail Review', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
            ],
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                // DETAIL BARU: ID Review
                Text(
                  'ID Review: ${review.id}', 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)
                ),
                const SizedBox(height: 4),

                // DETAIL BARU: ID Produk
                Text(
                  'ID Produk: ${review.productId}', 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)
                ),
                const Divider(),
                
                // Rating
                const Text('Rating:', style: TextStyle(fontWeight: FontWeight.bold)),
                _buildRatingStars(review.rating),
                const Divider(),
                
                // Isi Review
                const Text('Isi Review:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(review.review, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Tutup', style: TextStyle(color: primaryColor)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.productId == null ? 'Semua Review' : 'Review Produk',
          style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        elevation: 8,
      ),
      body: FutureBuilder<List<ModelReview>>(
        future: futureReviews, 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: primaryColor));
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text('Gagal memuat review: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.rate_review_outlined, size: 60, color: primaryColor.withOpacity(0.6)),
                  const SizedBox(height: 10),
                  const Text('Belum ada review untuk saat ini.', style: TextStyle(fontSize: 16)),
                ],
              ),
            );
          }

          final reviews = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: reviews.length,
            itemBuilder: (context, index) {
              final review = reviews[index];
              return _ReviewCard(
                review: review,
                onTap: _showReviewDetailDialog, 
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: _navigateToAddReview,
          backgroundColor: accentColor,
          foregroundColor: primaryColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          child: const Icon(Icons.add_comment),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
    final ModelReview review;
    final Function(ModelReview) onTap; 

    const _ReviewCard({required this.review, required this.onTap}); 

    Widget _buildRatingStars(int rating) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          return Icon(
            index < rating ? Icons.star : Icons.star_border,
            color: accentColor,
            size: 18,
          );
        }),
      );
    }

    @override
    Widget build(BuildContext context) {
      return GestureDetector(
        onTap: () => onTap(review),
        child: Card(
          elevation: 4,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Review Pengguna', 
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildRatingStars(review.rating),
                      ],
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black45) 
                  ],
                ),
                const Divider(color: Colors.black12, height: 20),
                Text(
                  review.review,
                  maxLines: 2, 
                  overflow: TextOverflow.ellipsis, 
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ],
            ),
          ),
        ),
      );
    }
}