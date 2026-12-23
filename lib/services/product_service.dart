import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'products';

  // Get real-time stream of products
  Stream<List<ProductModel>> getProductsStream() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Add new camera product (Create)
  Future<void> addProduct(ProductModel product) async {
    try {
      DocumentReference docRef = _firestore.collection(_collection).doc();
      ProductModel newProduct = ProductModel(
        id: docRef.id,
        name: product.name,
        brand: product.brand,
        category: product.category,
        price: product.price,
        oldPrice: product.oldPrice,
        description: product.description,
        imageUrl: product.imageUrl,
        specs: product.specs,
        stock: product.stock,
        sellerId: product.sellerId,
        rating: product.rating,
        reviewCount: product.reviewCount,
      );
      await docRef.set(newProduct.toMap());
    } catch (e) {
      debugPrint("Error adding product: $e");
      rethrow;
    }
  }

  // Update existing camera product (Update)
  Future<void> updateProduct(ProductModel product) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(product.id)
          .update(product.toMap());
    } catch (e) {
      debugPrint("Error updating product: $e");
      rethrow;
    }
  }

  // Delete camera product (Delete)
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection(_collection).doc(productId).delete();
    } catch (e) {
      debugPrint("Error deleting product: $e");
      rethrow;
    }
  }

  // Seed sample cameras if collection is empty
  Future<void> seedInitialDataIfEmpty(String currentUserId) async {
    try {
      final querySnapshot = await _firestore.collection(_collection).get();
      if (querySnapshot.docs.isEmpty) {
        final sampleProducts = [
          ProductModel(
            id: '',
            name: 'Sony A6700',
            brand: 'Sony',
            category: 'Cameras',
            price: 85000,
            oldPrice: 100000,
            description: 'Compact. Powerful. Perfect for creators. 24MP APS-C sensor with AI processing unit and 4K 60fps recording capability.',
            imageUrl: 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?q=80&w=600',
            specs: ['24MP APS-C', '4K 60fps', '5-Axis IBIS'],
            stock: 45,
            sellerId: currentUserId,
            rating: 4.8,
            reviewCount: 1200,
          ),
          ProductModel(
            id: '',
            name: 'Canon R50',
            brand: 'Canon',
            category: 'Cameras',
            price: 72000,
            oldPrice: 80000,
            description: 'Lightweight mirrorless camera with Dual Pixel CMOS AF II, 24.2MP sensor, and uncropped 4K video.',
            imageUrl: 'https://images.unsplash.com/photo-1502920917128-1aa500764cbd?q=80&w=600',
            specs: ['24.2MP', 'Dual Pixel AF', '4K Uncropped'],
            stock: 20,
            sellerId: currentUserId,
            rating: 4.7,
            reviewCount: 850,
          ),
          ProductModel(
            id: '',
            name: 'Canon RF 50mm f/1.8',
            brand: 'Canon',
            category: 'Lenses',
            price: 42000,
            oldPrice: 48000,
            description: 'Compact prime lens with fast f/1.8 aperture for beautiful background blur and crisp portraits.',
            imageUrl: 'https://images.unsplash.com/photo-1617005082133-548c4dd27f35?q=80&w=600',
            specs: ['50mm Prime', 'f/1.8 Aperture', 'STM Motor'],
            stock: 15,
            sellerId: currentUserId,
            rating: 4.9,
            reviewCount: 650,
          ),
        ];

        for (var product in sampleProducts) {
          await addProduct(product);
        }
      }
    } catch (e) {
      debugPrint("Error seeding data: $e");
    }
  }
}
