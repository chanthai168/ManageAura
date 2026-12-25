import 'package:flutter/foundation.dart';
import 'package:manage_aura/model/product.dart';
import 'package:manage_aura/model/supplier.dart';
import 'package:manage_aura/service/stock_service.dart';

class InventoryViewModel extends ChangeNotifier {
  final StockService stockService;

  InventoryViewModel({required this.stockService}) {
    stockService.addListener(_onStockChanged);
  }

  String _searchQuery = '';
  String? _errorMessage;

  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;

  List<Product> get products => stockService.searchProducts(query: _searchQuery);

  List<Supplier> get suppliers => stockService.shop.suppliers;

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  bool addProduct(Product product) {
    _errorMessage = null;
    try {
      stockService.addProduct(product);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  bool updateProduct(
    String productId, {
    required String name,
    required double price,
    required int quantity,
    int? lowStockThreshold,
    String? category,
    String? description,
    Supplier? supplier,
  }) {
    _errorMessage = null;
    try {
      stockService.updateProduct(
        productId,
        name: name,
        price: price,
        quantity: quantity,
        lowStockThreshold: lowStockThreshold,
        category: category,
        description: description,
        supplier: supplier,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void deleteProduct(String productId) {
    stockService.deleteProduct(productId);
  }

  void clearError() {
    _errorMessage = null;
  }

  void _onStockChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    stockService.removeListener(_onStockChanged);
    super.dispose();
  }
}
