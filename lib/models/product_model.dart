import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final double oldPrice;
  final String description;
  final String imageUrl;
  final List<String> specs;
  final int stock;
  final String sellerId;
  final double rating;
  final int reviewCount;
  final bool isFeatured;

  ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    this.oldPrice = 0.0,
    required this.description,
    required this.imageUrl,
    this.specs = const [],
    required this.stock,
    required this.sellerId,
    this.rating = 4.8,
    this.reviewCount = 12,
    this.isFeatured = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'category': category,
      'price': price,
      'oldPrice': oldPrice,
      'description': description,
      'imageUrl': imageUrl,
      'specs': specs,
      'stock': stock,
      'sellerId': sellerId,
      'rating': rating,
      'reviewCount': reviewCount,
      'isFeatured': isFeatured,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map, String docId) {
    return ProductModel(
      id: docId,
      name: map['name'] ?? '',
      brand: map['brand'] ?? '',
      category: map['category'] ?? 'Cameras',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      oldPrice: (map['oldPrice'] as num?)?.toDouble() ?? 0.0,
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?q=80&w=600',
      specs: List<String>.from(map['specs'] ?? []),
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      sellerId: map['sellerId'] ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 12,
      isFeatured: map['isFeatured'] ?? true,
    );
  }
}
