import 'package:flutter/foundation.dart';
import 'package:manage_aura/model/enums.dart';
import 'package:manage_aura/model/stock_transaction.dart';
import 'package:manage_aura/service/stock_service.dart';

class TransactionViewModel extends ChangeNotifier {
  final StockService stockService;

  TransactionViewModel({required this.stockService}) {
    stockService.addListener(_onStockChanged);
  }

  TransactionType? _selectedType;

  TransactionType? get selectedType => _selectedType;

  List<StockTransaction> get allTransactions =>
      stockService.getTransactions();

  List<StockTransaction> get transactions {
    final all = allTransactions;
    if (_selectedType == null) return all;
    return all.where((transaction) => transaction.type == _selectedType).toList();
  }

  void selectType(TransactionType? type) {
    _selectedType = type;
    notifyListeners();
  }

  int countFor(TransactionType type) =>
      allTransactions.where((transaction) => transaction.type == type).length;

  String productName(String productId) {
    for (final product in stockService.shop.products) {
      if (product.id == productId) return product.name;
    }
    return 'Unknown product';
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
