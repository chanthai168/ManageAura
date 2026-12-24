import 'package:flutter/foundation.dart';
import 'package:manage_aura/model/enums.dart';
import 'package:manage_aura/service/stock_service.dart';

class HomeViewModel extends ChangeNotifier {
  final StockService stockService;

  HomeViewModel({required this.stockService}) {
    stockService.addListener(notifyListeners);
  }

  /// Total revenue from today's stockOut (sales) transactions.
  double get todaySalesAmount {
    final todaySales = stockService.getTransactions(
      type: TransactionType.stockOut,
      period: TransactionPeriod.today,
    );

    return todaySales.fold(0.0, (sum, tx) {
      final product = stockService.getProduct(tx.productId);
      return sum + (product.price * tx.quantity);
    });
  }

  /// Number of completed sale transactions today.
  int get todayCompletedSales {
    return stockService
        .getTransactions(
          type: TransactionType.stockOut,
          period: TransactionPeriod.today,
        )
        .length;
  }

  /// Total units sold across today's stockOut transactions.
  int get todayUnitsSold {
    return stockService
        .getTransactions(
          type: TransactionType.stockOut,
          period: TransactionPeriod.today,
        )
        .fold(0, (sum, tx) => sum + tx.quantity);
  }

  /// Total number of distinct products in the shop.
  int get totalProducts => stockService.shop.products.length;

  /// Sum of quantities across all products in stock.
  int get totalUnitsInStock {
    return stockService.shop.products.fold(0, (sum, p) => sum + p.quantity);
  }

  /// Call this manually if you want to pull-to-refresh or sync after a sale.
  void refresh() {
    notifyListeners();
  }

  @override
  void dispose() {
    stockService.removeListener(notifyListeners);
    super.dispose();
  }
}