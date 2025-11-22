// File: lib/model/model_review.dart

class ModelReview {
  final int id;
  final int productId;
  final String review;
  final int rating;


  ModelReview({
    required this.id,
    required this.productId,
    required this.review,
    required this.rating,
    
  });

  // Konstruktor factory untuk membuat objek dari data JSON (Map)
  factory ModelReview.fromJson(Map<String, dynamic> json) {
    return ModelReview(
      id: json['id'] as int,
      productId: json['product_id'] as int,
   
      review: json['review'] as String,
      rating: json['rating'] as int,
     
    );
  }
}