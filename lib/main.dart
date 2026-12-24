import 'package:flutter/material.dart';
import 'package:manage_aura/features/home/view_model/home_view_model.dart';
import 'package:manage_aura/features/sale/view_model/sale_view_model.dart';
import 'package:manage_aura/features/supplier/view_model/supplier_view_model.dart';
import 'package:manage_aura/features/inventory/view_model/inventory_view_model.dart';
import 'package:manage_aura/features/transaction/view_model/transaction_view_model.dart';
import 'package:manage_aura/model/supplier.dart';
import 'package:provider/provider.dart';
import 'package:manage_aura/model/product.dart';
import 'package:manage_aura/model/shop.dart';
import 'package:manage_aura/router/router.dart';
import 'package:manage_aura/service/stock_service.dart';

void main() {
  
  Product product1 = Product(id: "1", name: "Product1", sku: "pro-1", price: 12, quantity: 10, imageUrl: "assets/product.png");
  Product product2 = Product(id: "2", name: "Product2", sku: "pro-2", price: 15, quantity: 8,  imageUrl: "assets/product.png");
  Product product3 = Product(id: "3", name: "Product3", sku: "pro-3", price: 20, quantity: 5,  imageUrl: "assets/product.png");
  Product product4 = Product(id: "4", name: "Product4", sku: "pro-4", price: 10, quantity: 0,  imageUrl: "assets/product.png"); // out of stockf stock test

  Supplier supplier = Supplier(name: "Do roro", email: "Dororo@gmail.com",phone: "0885639823");
  Supplier supplier1 = Supplier(name: "Ithachi", email: "Ithachi@gmail.com",phone: "0885639823");
  Supplier supplier2 = Supplier(name: "Sasory", email: "Sasory@gmail.com",phone: "0885639823");

  Shop shop = Shop("Do Roro Shop");
  StockService stockService = StockService(shop: shop);

  stockService.addProduct(product1);
  stockService.addProduct(product2);
  stockService.addProduct(product3);
  stockService.addProduct(product4);

  stockService.addSupplier(supplier);
  stockService.addSupplier(supplier1);
  stockService.addSupplier(supplier2);

  runApp(
    MultiProvider(
      providers: [

        ChangeNotifierProvider.value(value: stockService),

        ChangeNotifierProvider(
          create: (_) => HomeViewModel(stockService: stockService),
        ),

        ChangeNotifierProvider(
          create: (_) => SaleViewModel(stockService: stockService),
        ),
        
        ChangeNotifierProvider(
          create: (_) => SupplierViewModel(stockService: stockService),
        ),
        ChangeNotifierProvider(
          create: (_) => InventoryViewModel(stockService: stockService),
        ),
        ChangeNotifierProvider(
          create: (_) => TransactionViewModel(stockService: stockService),
        ),
      ],
      
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true),
        routerConfig: router,
      ),
    ),
  );
}
