import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _products = [];
  bool _isLoading = false;
  String? _error;

  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<ProductModel> get lowStockProducts =>
      _products.where((p) => p.isLowStock).toList();

  List<ProductModel> get outOfStockProducts =>
      _products.where((p) => p.isOutOfStock).toList();

  int get totalProducts => _products.length;
  int get lowStockCount => lowStockProducts.length;
  int get outOfStockCount => outOfStockProducts.length;

  // Charger tous les produits
  Future<void> loadProducts() async {
    _setLoading(true);
    _setError(null);

    try {
      _products = await _productService.getAllProducts();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Créer un produit
  Future<bool> createProduct({
    required String name,
    String? description,
    required int currentQuantity,
    required int alertThreshold,
    String? unit,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final newProduct = await _productService.createProduct(
        name: name,
        description: description,
        currentQuantity: currentQuantity,
        alertThreshold: alertThreshold,
        unit: unit,
      );

      _products.add(newProduct);
      _products.sort((a, b) => a.name.compareTo(b.name));
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Mettre à jour un produit
  Future<bool> updateProduct({
    required String productId,
    String? name,
    String? description,
    int? currentQuantity,
    int? alertThreshold,
    String? unit,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final updatedProduct = await _productService.updateProduct(
        productId: productId,
        name: name,
        description: description,
        currentQuantity: currentQuantity,
        alertThreshold: alertThreshold,
        unit: unit,
      );

      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = updatedProduct;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Supprimer un produit
  Future<bool> deleteProduct(String productId) async {
    _setLoading(true);
    _setError(null);

    try {
      await _productService.deleteProduct(productId);
      _products.removeWhere((p) => p.id == productId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Ajuster la quantité
  Future<bool> adjustQuantity({
    required String productId,
    required int adjustment,
  }) async {
    _setError(null);

    try {
      await _productService.adjustQuantity(
        productId: productId,
        adjustment: adjustment,
      );

      // Recharger le produit
      final updatedProduct = await _productService.getProductById(productId);
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = updatedProduct;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Rechercher un produit par nom
  List<ProductModel> searchProducts(String query) {
    if (query.isEmpty) return _products;

    final lowerQuery = query.toLowerCase();
    return _products.where((product) {
      return product.name.toLowerCase().contains(lowerQuery) ||
          (product.description?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
