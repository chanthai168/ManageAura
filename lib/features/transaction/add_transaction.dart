import 'package:flutter/material.dart';
import 'package:manage_aura/model/enums.dart';
import 'package:manage_aura/model/product.dart';
import 'package:manage_aura/service/stock_service.dart';
import 'package:provider/provider.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final formKey = GlobalKey<FormState>();
  final quantityController = TextEditingController();
  final noteController = TextEditingController();
  TransactionType type = TransactionType.stockIn;
  Product? product;

  @override
  void dispose() {
    quantityController.dispose();
    noteController.dispose();
    super.dispose();
  }

  String? checkQuantity(String? value) {
    final quantity = int.tryParse(value ?? '');
    if (quantity == null || quantity < 0) return 'Enter a whole number';
    if (type != TransactionType.adjust && quantity == 0) {
      return 'Must be more than 0';
    }
    if (type == TransactionType.stockOut &&
        product != null &&
        quantity > product!.quantity) {
      return 'Only ${product!.quantity} in stock';
    }
    return null;
  }

  void save() {
    if (!formKey.currentState!.validate()) return;

    final stock = context.read<StockService>();
    final quantity = int.parse(quantityController.text);
    final note = noteController.text.trim();

    if (type == TransactionType.stockIn) {
      // The supplier comes from the product
      stock.stockIn(product!.id, quantity,
          supplierId: product!.supplier?.id, note: note);
    } else if (type == TransactionType.stockOut) {
      stock.stockOut(product!.id, quantity, note: note);
    } else {
      stock.adjustStock(product!.id, quantity, note: note);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<StockService>().shop.products;

    return Scaffold(
      appBar: AppBar(title: const Text('Add transaction')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<TransactionType>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(
                    value: TransactionType.stockIn, child: Text('Stock in')),
                DropdownMenuItem(
                    value: TransactionType.stockOut, child: Text('Stock out')),
                DropdownMenuItem(
                    value: TransactionType.adjust, child: Text('Adjust')),
              ],
              onChanged: (value) => setState(() => type = value!),
            ),
            DropdownButtonFormField<Product>(
              decoration: const InputDecoration(labelText: 'Product'),
              items: [
                for (final p in products)
                  DropdownMenuItem(
                      value: p, child: Text('${p.name} (${p.quantity})')),
              ],
              onChanged: (value) => product = value,
              validator: (value) => value == null ? 'Choose a product' : null,
            ),
            TextFormField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: type == TransactionType.adjust
                    ? 'New quantity'
                    : 'Quantity',
              ),
              validator: checkQuantity,
            ),
            TextFormField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}