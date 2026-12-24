import 'package:flutter/foundation.dart';
import 'package:manage_aura/model/product.dart';
import 'package:manage_aura/service/stock_service.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get subtotal => product.price * quantity;
}

class SaleViewModel extends ChangeNotifier {
  final StockService stockService;

  SaleViewModel({required this.stockService}) {
    stockService.addListener(_onStockChanged);
  }

  String _searchQuery = '';
  final Map<String, CartItem> _cart = {};
  String? _errorMessage;

  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;

  List<Product> get products => stockService.searchProducts(query: _searchQuery);

  List<CartItem> get cartItems => _cart.values.toList();

  int get totalItems => _cart.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount => _cart.values.fold(0.0, (sum, item) => sum + item.subtotal);

  bool get isCartEmpty => _cart.isEmpty;

  int quantityInCart(String productId) => _cart[productId]?.quantity ?? 0;

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void addToCart(Product product) {
    _errorMessage = null;
    if (product.quantity <= 0) {
      _errorMessage = '${product.name} is out of stock';
      notifyListeners();
      return;
    }

    final existing = _cart[product.id];
    if (existing != null) {
      if (existing.quantity >= product.quantity) {
        _errorMessage = 'Only ${product.quantity} ${product.name} available';
        notifyListeners();
        return;
      }
      existing.quantity++;
    } else {
      _cart[product.id] = CartItem(product: product, quantity: 1);
    }
    notifyListeners();
  }

  void incrementQuantity(String productId) {
    _errorMessage = null;
    final item = _cart[productId];
    if (item == null) return;

    if (item.quantity >= item.product.quantity) {
      _errorMessage =
          'Only ${item.product.quantity} ${item.product.name} available';
      notifyListeners();
      return;
    }
    item.quantity++;
    notifyListeners();
  }

  void decrementQuantity(String productId) {
    _errorMessage = null;
    final item = _cart[productId];
    if (item == null) return;

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _cart.remove(productId);
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _errorMessage = null;
    notifyListeners();
  }

  /// Processes each item in the cart via StockService.stockOut.
  /// Returns true if checkout succeeded.
  bool checkout({String note = 'POS Sale'}) {
    if (_cart.isEmpty) {
      _errorMessage = 'Cart is empty';
      notifyListeners();
      return false;
    }

    try {
      // Validate all stock levels first so we don't partially deduct
      for (final item in _cart.values) {
        final current = stockService.getProduct(item.product.id);
        if (item.quantity > current.quantity) {
          throw StateError(
            'Insufficient stock for ${current.name}: requested ${item.quantity}, on hand ${current.quantity}',
          );
        }
      }

      // Deduct stock and record transactions
      for (final item in _cart.values) {
        stockService.stockOut(
          item.product.id,
          item.quantity,
          note: note,
        );
      }

      _cart.clear();
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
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