import 'package:flutter/material.dart';
import 'package:login/viewmodel/product_view_model.dart';
import 'package:provider/provider.dart';

class CategoriesScreen extends StatelessWidget {
  final Function(String)? onSelectCategory;

  const CategoriesScreen({super.key, this.onSelectCategory});

  final List<Map<String, dynamic>> _categoryData = const [
    {
      "name": "Electronics",
      "icon": Icons.devices,
      "color": Colors.blue,
      "image": "https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=500",
    },
    {
      "name": "Fashion",
      "icon": Icons.checkroom,
      "color": Colors.purple,
      "image": "https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=500",
    },
    {
      "name": "Footwear",
      "icon": Icons.directions_run,
      "color": Colors.orange,
      "image": "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500",
    },
    {
      "name": "Home & Living",
      "icon": Icons.weekend,
      "color": Colors.teal,
      "image": "https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=500",
    },
    {
      "name": "Beauty",
      "icon": Icons.face,
      "color": Colors.pink,
      "image": "https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=500",
    },
    {
      "name": "Sports",
      "icon": Icons.sports_tennis,
      "color": Colors.green,
      "image": "https://images.unsplash.com/photo-1517649763962-0c623266ddc0?w=500",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    final allProducts = vm.allProduct ?? [];

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        title: const Text(
          "Product Categories",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          itemCount: _categoryData.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (context, index) {
            final cat = _categoryData[index];
            final catName = cat["name"] as String;
            final count = allProducts.where((p) => (p.category ?? "General").toLowerCase() == catName.toLowerCase()).length;

            return GestureDetector(
              onTap: () {
                vm.setCategoryFilter(catName);
                if (onSelectCategory != null) {
                  onSelectCategory!(catName);
                }
              },
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3)),
                  ],
                ),
                child: Stack(
                  children: [
                    // Background Image with Dark Gradient Overlay
                    Positioned.fill(
                      child: Image.network(
                        cat["image"] as String,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(color: cat["color"] as Color);
                        },
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.2),
                              Colors.black.withOpacity(0.75),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),

                    // Icon & Category Info
                    Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(cat["icon"] as IconData, color: Colors.white, size: 24),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                catName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "$count Products",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
