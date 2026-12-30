import 'package:login/model/product_model.dart';
import 'package:login/repository/product_repo.dart';
import 'package:flutter/material.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductRepo _productRepo;

  ProductViewModel({required ProductRepo productRepo}) : _productRepo = productRepo;

  bool _visibility = false;
  bool get visibility => _visibility;

  updateVisibility(bool value) {
    _visibility = value;
    notifyListeners();
  }

  bool _loading = false;
  bool get loading => _loading;

  setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _error = "";
  String? get error => _error;

  setErrorMessage(String? value) {
    _error = value;
    notifyListeners();
  }

  ProductModel? _product;
  ProductModel? get product => _product;

  List<ProductModel>? _allProduct;
  List<ProductModel>? get allProduct => _allProduct;

  // Filter & Search states
  String _searchQuery = "";
  String get searchQuery => _searchQuery;

  String _selectedCategory = "All";
  String get selectedCategory => _selectedCategory;

  String _sortOption = "recent"; // "recent", "price_low", "price_high"
  String get sortOption => _sortOption;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSortOption(String sort) {
    _sortOption = sort;
    notifyListeners();
  }

  /// Get filtered and sorted products list
  List<ProductModel> get filteredProducts {
    if (_allProduct == null) return [];

    List<ProductModel> list = List.from(_allProduct!);

    // Filter by category
    if (_selectedCategory != "All") {
      list = list.where((item) => (item.category ?? "General").toLowerCase() == _selectedCategory.toLowerCase()).toList();
    }

    // Filter by search query
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where((item) {
        final name = (item.name ?? "").toLowerCase();
        final desc = (item.description ?? "").toLowerCase();
        final cat = (item.category ?? "").toLowerCase();
        return name.contains(q) || desc.contains(q) || cat.contains(q);
      }).toList();
    }

    // Apply sorting
    if (_sortOption == "price_low") {
      list.sort((a, b) => a.finalPrice.compareTo(b.finalPrice));
    } else if (_sortOption == "price_high") {
      list.sort((a, b) => b.finalPrice.compareTo(a.finalPrice));
    } else {
      // default: recent
      list.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
    }

    return list;
  }

  /// Get Instagram Story Highlights (products marked isHighlight == true or first items)
  List<ProductModel> get highlightProducts {
    if (_allProduct == null || _allProduct!.isEmpty) return [];
    final highlights = _allProduct!.where((item) => item.isHighlight).toList();
    if (highlights.isEmpty) {
      return _allProduct!.take(6).toList();
    }
    return highlights;
  }

  Future<void> getProductById(String id) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      final data = await _productRepo.getProductById(id);
      _product = data;
    } on Exception catch (e) {
      setErrorMessage(e.toString());
      _product = null;
    } finally {
      setLoading(false);
    }
  }

  Future<void> getAllProduct() async {
    setLoading(true);
    setErrorMessage(null);
    try {
      final data = await _productRepo.getAllProduct();
      _allProduct = data;
    } on Exception catch (e) {
      setErrorMessage(e.toString());
      _allProduct = [];
    } finally {
      setLoading(false);
    }
  }

  Future<bool> addProduct(ProductModel model) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await _productRepo.addProduct(model);
      await getAllProduct();
      return true;
    } on Exception catch (e) {
      setErrorMessage(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> deleteProduct(String id) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await _productRepo.deleteProduct(id);
      await getAllProduct();
      return true;
    } on Exception catch (e) {
      setErrorMessage(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> editProduct(ProductModel model) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await _productRepo.editProduct(model);
      await getAllProduct();
      return true;
    } on Exception catch (e) {
      setErrorMessage(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<void> toggleAvailability(ProductModel model) async {
    model.isAvailable = !model.isAvailable;
    await editProduct(model);
  }

  Future<void> toggleHighlight(ProductModel model) async {
    model.isHighlight = !model.isHighlight;
    await editProduct(model);
  }
}
