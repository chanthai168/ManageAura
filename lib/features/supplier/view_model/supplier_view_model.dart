import 'package:flutter/foundation.dart';
import 'package:manage_aura/model/supplier.dart';
import 'package:manage_aura/service/stock_service.dart';

class SupplierViewModel extends ChangeNotifier {
  final StockService stockService;

  SupplierViewModel({required this.stockService}) {
    stockService.addListener(_onStockChanged);
  }

  String _searchQuery = '';
  String? _errorMessage;

  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;

  /// Number of products currently linked to a supplier.
  int productCountFor(String supplierId) {
    return stockService.shop.products
        .where((p) => p.supplier?.id == supplierId)
        .length;
  }

  List<Supplier> get suppliers {
    final q = _searchQuery.trim().toLowerCase();
    final list = stockService.shop.suppliers.where((s) {
      final matchesQuery = q.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.id.toLowerCase().contains(q) ||
          s.phone.toLowerCase().contains(q) ||
          s.email.toLowerCase().contains(q);

      if (!matchesQuery) return false;
      return true;
    }).toList();

    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  bool addSupplier({
    required String name,
    String phone = '',
    String email = '',
  }) {
    _errorMessage = null;
    try {
      final supplier = Supplier(
        name: name.trim(),
        phone: phone.trim(),
        email: email.trim(),
      );
      stockService.addSupplier(supplier);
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