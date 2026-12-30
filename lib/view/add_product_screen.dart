import 'dart:io';

import 'package:login/model/product_model.dart';
import 'package:login/viewmodel/image_view_model.dart';
import 'package:login/viewmodel/product_view_model.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ManageProductScreen extends StatefulWidget {
  final String? id;

  const ManageProductScreen({super.key, this.id});

  @override
  State<ManageProductScreen> createState() => _ManageProductScreenState();
}

class _ManageProductScreenState extends State<ManageProductScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descController = TextEditingController();
  final discountController = TextEditingController();
  final imageUrlInputController = TextEditingController();

  String _selectedCategory = "Electronics";
  bool _isAvailable = true;
  bool _isHighlight = false;

  final List<String> _categories = [
    "Electronics",
    "Fashion",
    "Footwear",
    "Home & Living",
    "Beauty",
    "Sports",
    "General"
  ];

  final List<String> _productImages = [];
  final picker = ImagePicker();
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.id != null) {
        await context.read<ProductViewModel>().getProductById(widget.id!);
        final p = context.read<ProductViewModel>().product;
        if (p != null && mounted) {
          setState(() {
            nameController.text = p.name ?? "";
            priceController.text = p.price != null ? p.price.toString() : "";
            descController.text = p.description ?? "";
            discountController.text = p.discount != null && p.discount! > 0 ? p.discount.toString() : "";
            _selectedCategory = _categories.contains(p.category) ? p.category! : _categories.first;
            _isAvailable = p.isAvailable;
            _isHighlight = p.isHighlight;
            _productImages.clear();
            _productImages.addAll(p.allImages);
          });
        }
      }
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    descController.dispose();
    discountController.dispose();
    imageUrlInputController.dispose();
    super.dispose();
  }

  /// Show bottom sheet with 4 image source options
  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Text(
                  "Select Image Source",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.photo_library, color: Colors.purple),
                  title: const Text("Device Gallery"),
                  subtitle: const Text("Pick an image from your phone photo gallery"),
                  onTap: () {
                    Navigator.pop(context);
                    _pickFromGallery();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: Colors.blue),
                  title: const Text("Camera"),
                  subtitle: const Text("Take a new photo using device camera"),
                  onTap: () {
                    Navigator.pop(context);
                    _pickFromCamera();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.computer, color: Colors.teal),
                  title: const Text("Computer / Local File"),
                  subtitle: const Text("Browse files or enter computer image file path"),
                  onTap: () {
                    Navigator.pop(context);
                    _showComputerFilePicker();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.travel_explore, color: Colors.amber),
                  title: const Text("Google Images / Web URL"),
                  subtitle: const Text("Search or paste image web link"),
                  onTap: () {
                    Navigator.pop(context);
                    _showWebUrlPickerDialog();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickFromGallery() async {
    if (_isPicking) return;
    _isPicking = true;
    try {
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        _addImageUrl(picked.path);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error picking from gallery: $e");
    } finally {
      _isPicking = false;
    }
  }

  Future<void> _pickFromCamera() async {
    if (_isPicking) return;
    _isPicking = true;
    try {
      final picked = await picker.pickImage(source: ImageSource.camera);
      if (picked != null) {
        _addImageUrl(picked.path);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error capturing camera photo: $e");
    } finally {
      _isPicking = false;
    }
  }

  void _showComputerFilePicker() {
    final pathController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Select Computer File Path"),
          content: TextField(
            controller: pathController,
            decoration: const InputDecoration(
              labelText: "File Path or Image Name",
              hintText: "e.g., C:/Users/Pictures/product.jpg",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final path = pathController.text.trim();
                if (path.isNotEmpty) {
                  _addImageUrl(path);
                  Navigator.pop(context);
                }
              },
              child: const Text("Add Image"),
            ),
          ],
        );
      },
    );
  }

  void _showWebUrlPickerDialog() {
    imageUrlInputController.clear();
    final List<String> presetImages = [
      "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600",
      "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600",
      "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600",
      "https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=600",
      "https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=600",
      "https://images.unsplash.com/photo-1560343090-f0409e92791a?w=600",
    ];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Google Images / Web URL"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Paste image URL:"),
                const SizedBox(height: 8),
                TextField(
                  controller: imageUrlInputController,
                  decoration: const InputDecoration(
                    hintText: "https://example.com/image.jpg",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Or select from Google sample product images:",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 90,
                  width: double.maxFinite,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: presetImages.length,
                    itemBuilder: (context, index) {
                      final url = presetImages[index];
                      return GestureDetector(
                        onTap: () {
                          imageUrlInputController.text = url;
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                            image: DecorationImage(
                              image: NetworkImage(url),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final url = imageUrlInputController.text.trim();
                if (url.isNotEmpty) {
                  _addImageUrl(url);
                  Navigator.pop(context);
                } else {
                  Fluttertoast.showToast(msg: "Please enter or select an image URL");
                }
              },
              child: const Text("Add Image"),
            ),
          ],
        );
      },
    );
  }

  void _addImageUrl(String url) {
    setState(() {
      if (!_productImages.contains(url)) {
        _productImages.add(url);
      }
    });
  }

  void _removeImage(int index) {
    setState(() {
      _productImages.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          widget.id == null ? "Add New Product" : "Edit Product",
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Images Section Header
              const Text(
                "Product Images",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Image Carousel / Thumbnail strip
              Container(
                height: 140,
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _productImages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_photo_alternate_outlined, size: 40, color: Colors.grey),
                            const SizedBox(height: 6),
                            const Text("No images added yet", style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: _showImageSourcePicker,
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text("Add Images"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.pinkAccent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _productImages.length + 1,
                        itemBuilder: (context, index) {
                          if (index == _productImages.length) {
                            return GestureDetector(
                              onTap: _showImageSourcePicker,
                              child: Container(
                                width: 100,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade400),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo, color: Colors.pinkAccent, size: 28),
                                    SizedBox(height: 4),
                                    Text("Add More", style: TextStyle(fontSize: 11, color: Colors.pinkAccent)),
                                  ],
                                ),
                              ),
                            );
                          }

                          final imgUrl = _productImages[index];
                          final isFile = !imgUrl.startsWith("http");

                          return Stack(
                            children: [
                              Container(
                                width: 100,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: index == 0 ? Colors.pinkAccent : Colors.grey.shade300, width: index == 0 ? 2 : 1),
                                  image: DecorationImage(
                                    image: (isFile ? FileImage(File(imgUrl)) : NetworkImage(imgUrl)) as ImageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              if (index == 0)
                                Positioned(
                                  left: 4,
                                  top: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.black87,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text("Primary", style: TextStyle(color: Colors.white, fontSize: 9)),
                                  ),
                                ),
                              Positioned(
                                right: 12,
                                top: 4,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, color: Colors.white, size: 14),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),

              Center(
                child: OutlinedButton.icon(
                  onPressed: _showImageSourcePicker,
                  icon: const Icon(Icons.add_photo_alternate, color: Colors.pinkAccent),
                  label: const Text("Add Images from Gallery / Camera / Web"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.pinkAccent,
                    side: const BorderSide(color: Colors.pinkAccent),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Product Details Section Header
              const Text(
                "Product Details",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Product Name
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Product Name *",
                  hintText: "e.g., Wireless Noise-Canceling Headphones",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return "Please enter product name";
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Category & Price Row
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: "Category",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: _categories.map((cat) {
                        return DropdownMenuItem(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedCategory = val;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: "Price (\$) *",
                        hintText: "99.99",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return "Enter price";
                        if (double.tryParse(val.trim()) == null) return "Invalid price";
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Discount
              TextFormField(
                controller: discountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: "Discount Percentage (%)",
                  hintText: "e.g., 15 (Optional)",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 14),

              // Description
              TextFormField(
                controller: descController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: "Description",
                  hintText: "Add product features, specs, and details...",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Status Toggles Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      activeColor: Colors.green,
                      title: const Text("In Stock / Available", style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(_isAvailable ? "Product is ready for purchase" : "Marked as Out of Stock"),
                      value: _isAvailable,
                      onChanged: (val) {
                        setState(() {
                          _isAvailable = val;
                        });
                      },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      activeColor: Colors.pinkAccent,
                      title: const Text("Pin to Instagram Story Highlights", style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: const Text("Feature this product in top story highlight circles"),
                      value: _isHighlight,
                      onChanged: (val) {
                        setState(() {
                          _isHighlight = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 2,
                  ),
                  onPressed: vm.loading
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;

                          final name = nameController.text.trim();
                          final price = double.parse(priceController.text.trim());
                          final desc = descController.text.trim();
                          final discount = double.tryParse(discountController.text.trim()) ?? 0.0;
                          final imgs = _productImages.isNotEmpty ? _productImages : ["https://picsum.photos/400/400"];

                          final model = ProductModel(
                            id: widget.id,
                            name: name,
                            price: price,
                            description: desc,
                            category: _selectedCategory,
                            imageURL: imgs.first,
                            images: imgs,
                            isAvailable: _isAvailable,
                            discount: discount,
                            isHighlight: _isHighlight,
                            createdAt: DateTime.now().millisecondsSinceEpoch,
                          );

                          bool success = false;
                          if (widget.id == null) {
                            success = await vm.addProduct(model);
                          } else {
                            success = await vm.editProduct(model);
                          }

                          if (!mounted) return;
                          if (success) {
                            Fluttertoast.showToast(
                              msg: widget.id == null ? "Product added successfully!" : "Product updated!",
                            );
                            Navigator.pop(context);
                          } else {
                            Fluttertoast.showToast(msg: vm.error ?? "Operation failed");
                          }
                        },
                  child: vm.loading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          widget.id == null ? "Publish Product" : "Save Changes",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
