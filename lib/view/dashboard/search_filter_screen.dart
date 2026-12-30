import 'package:flutter/material.dart';
import 'package:login/view/dashboard/product_detail_screen.dart';
import 'package:login/view/dashboard/widgets/product_card.dart';
import 'package:login/viewmodel/product_view_model.dart';
import 'package:provider/provider.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    "All",
    "Electronics",
    "Fashion",
    "Footwear",
    "Home & Living",
    "Beauty",
    "Sports",
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    final products = vm.filteredProducts;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        title: Container(
          height: 42,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (val) {
              vm.setSearchQuery(val);
            },
            decoration: InputDecoration(
              hintText: "Search products by name or tag...",
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        vm.setSearchQuery("");
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Horizontal Category Filter Chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = vm.selectedCategory.toLowerCase() == cat.toLowerCase();

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(cat),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                      ),
                      selectedColor: Colors.pinkAccent,
                      backgroundColor: Colors.grey.shade100,
                      checkmarkColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? Colors.pinkAccent : Colors.grey.shade300,
                        ),
                      ),
                      onSelected: (selected) {
                        vm.setCategoryFilter(cat);
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          // Sorting Bar & Result Count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${products.length} Products Found",
                  style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54),
                ),
                DropdownButton<String>(
                  value: vm.sortOption,
                  underline: const SizedBox(),
                  icon: const Icon(Icons.sort, color: Colors.pinkAccent, size: 20),
                  items: const [
                    DropdownMenuItem(value: "recent", child: Text("Sort: Recently Added")),
                    DropdownMenuItem(value: "price_low", child: Text("Sort: Price Low to High")),
                    DropdownMenuItem(value: "price_high", child: Text("Sort: Price High to Low")),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      vm.setSortOption(val);
                    }
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Product Results Grid / Feed
          Expanded(
            child: products.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          "No matching products found",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Try searching for another keyword or clearing category filters.",
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 8),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return ProductCard(
                        data: product,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailScreen(product: product),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
