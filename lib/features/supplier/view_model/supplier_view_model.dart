import 'package:flutter/foundation.dart';
import 'package:manage_aura/model/supplier.dart';
import 'package:manage_aura/service/stock_service.dart';

enum SupplierFilter { all, withPhone, withEmail, active }

class SupplierViewModel extends ChangeNotifier {
  final StockService stockService;

  SupplierViewModel({required this.stockService});

  String _searchQuery = '';
  SupplierFilter _selectedFilter = SupplierFilter.all;
  String? _errorMessage;

  String get searchQuery => _searchQuery;
  SupplierFilter get selectedFilter => _selectedFilter;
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

      switch (_selectedFilter) {
        case SupplierFilter.all:
          return true;
        case SupplierFilter.withPhone:
          return s.phone.trim().isNotEmpty;
        case SupplierFilter.withEmail:
          return s.email.trim().isNotEmpty;
        case SupplierFilter.active:
          return productCountFor(s.id) > 0;
      }
    }).toList();

    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  Map<SupplierFilter, int> get filterCounts => {
        SupplierFilter.all: stockService.shop.suppliers.length,
        SupplierFilter.withPhone: stockService.shop.suppliers
            .where((s) => s.phone.trim().isNotEmpty)
            .length,
        SupplierFilter.withEmail: stockService.shop.suppliers
            .where((s) => s.email.trim().isNotEmpty)
            .length,
        SupplierFilter.active: stockService.shop.suppliers
            .where((s) => productCountFor(s.id) > 0)
            .length,
      };

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(SupplierFilter filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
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
      _errorMessage = e
          .toString()
          .replaceFirst('Bad state: ', '')
          .replaceFirst('Invalid argument(s): ', '');
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
  }
}