import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:login/model/product_model.dart';
import 'package:login/view/add_product_screen.dart';
import 'package:login/viewmodel/product_view_model.dart';
import 'package:provider/provider.dart';

class ProductCard extends StatefulWidget {
  final ProductModel data;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.data,
    this.onTap,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool isLiked = false;
  bool isBookmarked = false;
  int currentImageIndex = 0;
  final PageController _pageController = PageController();

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Delete Product"),
          content: Text("Are you sure you want to delete '${widget.data.name}'? This action cannot be undone."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                final vm = context.read<ProductViewModel>();
                final success = await vm.deleteProduct(widget.data.id ?? "");
                if (success) {
                  Fluttertoast.showToast(msg: "Product deleted");
                }
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildImageWidget(String url) {
    if (url.startsWith("http")) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade200,
            child: const Center(
              child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
            ),
          );
        },
      );
    } else {
      final file = File(url);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover, width: double.infinity);
      }
      return Container(
        color: Colors.grey.shade200,
        child: const Center(
          child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.data.allImages;
    final hasDiscount = (widget.data.discount ?? 0) > 0;
    final origPrice = widget.data.price ?? 0.0;
    final finalPrice = widget.data.finalPrice;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Post Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                // Instagram Story Style Gradient Border Avatar
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.amber, Colors.pink, Colors.purple],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.pink.shade50,
                      child: Text(
                        (widget.data.category ?? "P").substring(0, 1).toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.pinkAccent, fontSize: 14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.data.name ?? "Unnamed Product",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        "#${widget.data.category ?? 'General'}",
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                // Overflow Menu
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.black87),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onSelected: (val) {
                    if (val == "edit") {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ManageProductScreen(id: widget.data.id),
                        ),
                      );
                    } else if (val == "delete") {
                      _confirmDelete(context);
                    } else if (val == "stock") {
                      context.read<ProductViewModel>().toggleAvailability(widget.data);
                    } else if (val == "highlight") {
                      context.read<ProductViewModel>().toggleHighlight(widget.data);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: "edit",
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18, color: Colors.blue),
                          SizedBox(width: 10),
                          Text("Edit Product"),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: "stock",
                      child: Row(
                        children: [
                          Icon(
                            widget.data.isAvailable ? Icons.remove_shopping_cart : Icons.add_shopping_cart,
                            size: 18,
                            color: widget.data.isAvailable ? Colors.orange : Colors.green,
                          ),
                          const SizedBox(width: 10),
                          Text(widget.data.isAvailable ? "Mark Out of Stock" : "Mark In Stock"),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: "highlight",
                      child: Row(
                        children: [
                          Icon(
                            widget.data.isHighlight ? Icons.star_border : Icons.star,
                            size: 18,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 10),
                          Text(widget.data.isHighlight ? "Remove from Highlights" : "Add to Story Highlights"),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: "delete",
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 18, color: Colors.red),
                          SizedBox(width: 10),
                          Text("Delete Product", style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. Main Post Image / Image Carousel
          GestureDetector(
            onDoubleTap: () {
              setState(() {
                isLiked = true;
              });
              Fluttertoast.showToast(msg: "Added to favorites ❤️");
            },
            onTap: widget.onTap,
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.1,
                  child: images.length > 1
                      ? PageView.builder(
                          controller: _pageController,
                          itemCount: images.length,
                          onPageChanged: (idx) {
                            setState(() {
                              currentImageIndex = idx;
                            });
                          },
                          itemBuilder: (context, idx) {
                            return _buildImageWidget(images[idx]);
                          },
                        )
                      : _buildImageWidget(images.first),
                ),

                // In Stock / Out of Stock Badge
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: widget.data.isAvailable ? Colors.green.shade600 : Colors.red.shade600,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.data.isAvailable ? Icons.check_circle : Icons.cancel,
                          color: Colors.white,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.data.isAvailable ? "In Stock" : "Out of Stock",
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),

                // Discount Badge
                if (hasDiscount)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
                        ],
                      ),
                      child: Text(
                        "${widget.data.discount!.toStringAsFixed(0)}% OFF",
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                // Dots indicator for multiple images
                if (images.length > 1)
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(images.length, (idx) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          height: 6,
                          width: currentImageIndex == idx ? 16 : 6,
                          decoration: BoxDecoration(
                            color: currentImageIndex == idx ? Colors.white : Colors.white.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        );
                      }),
                    ),
                  ),
              ],
            ),
          ),

          // 3. Action Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    isLiked ? Icons.favorite : Icons.favorite_border,
                    color: isLiked ? Colors.red : Colors.black87,
                  ),
                  onPressed: () {
                    setState(() {
                      isLiked = !isLiked;
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.chat_bubble_outline, color: Colors.black87),
                  onPressed: () {
                    Fluttertoast.showToast(msg: "Comments section coming soon");
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.send_outlined, color: Colors.black87),
                  onPressed: () {
                    Fluttertoast.showToast(msg: "Product link copied to share!");
                  },
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: isBookmarked ? Colors.black87 : Colors.black87,
                  ),
                  onPressed: () {
                    setState(() {
                      isBookmarked = !isBookmarked;
                    });
                    Fluttertoast.showToast(
                      msg: isBookmarked ? "Saved to wishlist" : "Removed from wishlist",
                    );
                  },
                ),
              ],
            ),
          ),

          // 4. Caption & Product Details
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Price Display
                Row(
                  children: [
                    Text(
                      "\$${finalPrice.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    if (hasDiscount) ...[
                      const SizedBox(width: 8),
                      Text(
                        "\$${origPrice.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 14,
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),

                // Description Caption
                RichText(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: const TextStyle(color: Colors.black87, fontSize: 13),
                    children: [
                      TextSpan(
                        text: "${widget.data.name ?? ''}  ",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: widget.data.description ?? 'No description provided.'),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
