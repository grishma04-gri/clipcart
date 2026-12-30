import 'package:login/model/product_model.dart';
import 'package:login/repository/product_repo.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductRepoImpl implements ProductRepo {
  final FirebaseFirestore firestore;

  ProductRepoImpl({FirebaseFirestore? db})
      :firestore = db ?? FirebaseFirestore.instance;

  // In-memory fallback list initialized with sample products
  final List<ProductModel> _localProducts = [
    ProductModel(
      id: "prod_1",
      name: "Nike Air Max 270",
      price: 150.0,
      description: "Premium athletic sneakers with max air cushioning and breathable mesh design.",
      imageURL: "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600",
      images: [
        "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600",
        "https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=600",
        "https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=600",
      ],
      category: "Footwear",
      isAvailable: true,
      discount: 15.0,
      isHighlight: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
    ),
    ProductModel(
      id: "prod_2",
      name: "Apple Watch Ultra 2",
      price: 799.0,
      description: "Rugged 49mm titanium case, precision dual-frequency GPS, and up to 36 hours battery life.",
      imageURL: "https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=600",
      images: [
        "https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=600",
        "https://images.unsplash.com/photo-1508685096489-7aacd43bd3b1?w=600",
      ],
      category: "Electronics",
      isAvailable: true,
      discount: 10.0,
      isHighlight: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)).millisecondsSinceEpoch,
    ),
    ProductModel(
      id: "prod_3",
      name: "Sony WH-1000XM5 Wireless Headphones",
      price: 399.0,
      description: "Industry-leading noise canceling with 8 microphones and Auto NC Optimizer.",
      imageURL: "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600",
      images: [
        "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600",
        "https://images.unsplash.com/photo-1484704849700-f032a568e944?w=600",
      ],
      category: "Electronics",
      isAvailable: true,
      discount: 0.0,
      isHighlight: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch,
    ),
    ProductModel(
      id: "prod_4",
      name: "Minimalist Leather Backpack",
      price: 185.0,
      description: "Handcrafted full-grain leather backpack designed for daily travel and laptop storage.",
      imageURL: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=600",
      images: [
        "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=600",
        "https://images.unsplash.com/photo-1622560480605-d83c853bc5c3?w=600",
      ],
      category: "Fashion",
      isAvailable: true,
      discount: 20.0,
      isHighlight: false,
      createdAt: DateTime.now().subtract(const Duration(days: 2)).millisecondsSinceEpoch,
    ),
    ProductModel(
      id: "prod_5",
      name: "Ray-Ban Aviator Classic Sunglasses",
      price: 163.0,
      description: "Iconic gold frame sunglasses with crystal green lenses and 100% UV protection.",
      imageURL: "https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=600",
      images: [
        "https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=600",
      ],
      category: "Fashion",
      isAvailable: false,
      discount: 0.0,
      isHighlight: true,
      createdAt: DateTime.now().subtract(const Duration(days: 3)).millisecondsSinceEpoch,
    ),
    ProductModel(
      id: "prod_6",
      name: "MacBook Pro 16\" M3 Max",
      price: 2499.0,
      description: "Mind-blowing performance with Liquid Retina XDR display and up to 22 hours battery.",
      imageURL: "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=600",
      images: [
        "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=600",
        "https://images.unsplash.com/photo-1611186871348-b1ce696e52c9?w=600",
      ],
      category: "Electronics",
      isAvailable: true,
      discount: 5.0,
      isHighlight: true,
      createdAt: DateTime.now().subtract(const Duration(days: 4)).millisecondsSinceEpoch,
    ),
  ];

  @override
  Future<void> addProduct(ProductModel model) async {
    try {
      final docRef = firestore.collection("product").doc();
      final id = docRef.id;
      model.id = id;
      await docRef.set(model.toMap());
    } catch (_) {
      // Fallback to local storage if Firestore fails
      if (model.id == null || model.id!.isEmpty) {
        model.id = "prod_${DateTime.now().millisecondsSinceEpoch}";
      }
    }
    // Always update local cache
    final index = _localProducts.indexWhere((element) => element.id == model.id);
    if (index >= 0) {
      _localProducts[index] = model;
    } else {
      _localProducts.insert(0, model);
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    try {
      await firestore.collection("product").doc(id).delete();
    } catch (_) {}
    _localProducts.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> editProduct(ProductModel model) async {
    try {
      await firestore
          .collection("product")
          .doc(model.id)
          .update(model.toMap());
    } catch (_) {}
    final index = _localProducts.indexWhere((element) => element.id == model.id);
    if (index >= 0) {
      _localProducts[index] = model;
    } else {
      _localProducts.insert(0, model);
    }
  }

  @override
  Future<List<ProductModel>> getAllProduct() async {
    try {
      final snapshot = await firestore.collection("product").get();
      if (snapshot.docs.isNotEmpty) {
        final List<ProductModel> firestoreProducts = [];
        for (var doc in snapshot.docs) {
          firestoreProducts.add(ProductModel.fromMap(doc.data()));
        }
        // Sync local cache with Firestore
        for (var item in firestoreProducts) {
          final idx = _localProducts.indexWhere((e) => e.id == item.id);
          if (idx >= 0) {
            _localProducts[idx] = item;
          } else {
            _localProducts.insert(0, item);
          }
        }
      }
    } catch (_) {}
    return List.from(_localProducts);
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    try {
      final doc = await firestore.collection("product").doc(id).get();
      if (doc.exists && doc.data() != null) {
        return ProductModel.fromMap(doc.data()!);
      }
    } catch (_) {}

    final localMatch = _localProducts.firstWhere(
      (element) => element.id == id,
      orElse: () => _localProducts.first,
    );
    return localMatch;
  }
}
