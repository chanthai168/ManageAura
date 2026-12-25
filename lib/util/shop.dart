import '../model/product.dart';
import '../model/stock_transaction.dart';
import '../model/supplier.dart';

class Shop {
  final String name;
  final List<Product> products = [];
  final List<Supplier> suppliers = [];
  final List<StockTransaction> transactions = [];

  Shop(this.name) {
    if (name.trim().isEmpty) throw ArgumentError('Shop name cannot be empty');
  }
}
