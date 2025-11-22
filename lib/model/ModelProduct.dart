class ModelProduct {
  final int id;
  final String name;
  final String? image;
  final double price;
  final String? Description;

  ModelProduct({
    required this.id,
    required this.name,
    this.image,
    required this.price,
    this.Description,
  });

  factory ModelProduct.fromJson(Map<String, dynamic> json) {
    return ModelProduct(
      id: json['id'],
      name: json['name'] ?? 'No Name',
      image: json['image'], // Bisa null
      price: (json['price'] ?? 0).toDouble(),
      Description: json['Description'], // Bisa null
    );
  }
}
