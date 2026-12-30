class ProductModel {
  String? id;
  String? name;
  double? price;
  String? description;
  String? imageURL;
  List<String>? images;
  String? category;
  bool isAvailable;
  double? discount;
  bool isHighlight;
  int? createdAt;

  ProductModel({
    this.id,
    this.name,
    this.price,
    this.description,
    this.imageURL,
    this.images,
    this.category,
    this.isAvailable = true,
    this.discount,
    this.isHighlight = false,
    this.createdAt,
  });

  /// Helper to get all image URLs (combining imageURL and images list)
  List<String> get allImages {
    final List<String> list = [];
    if (images != null && images!.isNotEmpty) {
      list.addAll(images!);
    }
    if (imageURL != null && imageURL!.isNotEmpty && !list.contains(imageURL)) {
      list.insert(0, imageURL!);
    }
    if (list.isEmpty) {
      list.add("https://picsum.photos/400/400"); // fallback placeholder
    }
    return list;
  }

  /// Helper to get the primary display image
  String get primaryImage {
    if (allImages.isNotEmpty) {
      return allImages.first;
    }
    return imageURL ?? "https://picsum.photos/400/400";
  }

  /// Helper to calculate final price after discount
  double get finalPrice {
    final p = price ?? 0.0;
    final d = discount ?? 0.0;
    if (d > 0 && d <= 100) {
      return p - (p * (d / 100));
    }
    return p;
  }

  Map<String, dynamic> toMap() {
    final imgs = images ?? (imageURL != null ? [imageURL!] : []);
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'imageURL': imageURL ?? (imgs.isNotEmpty ? imgs.first : null),
      'images': imgs,
      'category': category ?? "General",
      'isAvailable': isAvailable,
      'discount': discount ?? 0.0,
      'isHighlight': isHighlight,
      'createdAt': createdAt ?? DateTime.now().millisecondsSinceEpoch,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    final rawImages = map['images'];
    List<String> parsedImages = [];
    if (rawImages is List) {
      parsedImages = rawImages.map((e) => e.toString()).toList();
    } else if (map['imageURL'] != null && map['imageURL'].toString().isNotEmpty) {
      parsedImages = [map['imageURL'].toString()];
    }

    return ProductModel(
      id: map['id'] as String?,
      name: map['name'] as String?,
      price: (map['price'] as num?)?.toDouble(),
      description: map['description'] as String?,
      imageURL: map['imageURL'] as String?,
      images: parsedImages,
      category: (map['category'] as String?) ?? "General",
      isAvailable: (map['isAvailable'] as bool?) ?? true,
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      isHighlight: (map['isHighlight'] as bool?) ?? false,
      createdAt: (map['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}
