import 'package:flutter/material.dart';
import 'package:manage_aura/features/inventory/view_model/inventory_view_model.dart';
import 'package:manage_aura/model/product.dart';
import 'package:manage_aura/model/supplier.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

// One form for both adding and editing a product.
class AddProductScreen extends StatefulWidget {
  final Product? product; // null = add a new product

  const AddProductScreen({super.key, this.product});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final skuController = TextEditingController();
  final priceController = TextEditingController();
  final quantityController = TextEditingController();
  Supplier? selectedSupplier;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    // When editing, fill the inputs with the old values.
    final product = widget.product;
    if (product != null) {
      nameController.text = product.name;
      skuController.text = product.sku;
      priceController.text = product.price.toString();
      quantityController.text = product.quantity.toString();
      selectedSupplier = product.supplier;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    skuController.dispose();
    priceController.dispose();
    quantityController.dispose();
    super.dispose();
  }

  // Validation
  String? checkName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    return null;
  }

  String? checkSku(String? value) {
    final sku = (value ?? '').trim();
    if (sku.isEmpty) return 'SKU is required';
    if (isEditing) return null;

    // Loop: the SKU must not be used by another product.
    for (final p in context.read<InventoryViewModel>().products) {
      if (p.sku == sku) return 'This SKU already exists';
    }
    return null;
  }

  String? checkPrice(String? value) {
    final price = double.tryParse(value ?? '');
    if (price == null || !price.isFinite || price < 0) {
      return 'Enter a valid price';
    }
    return null;
  }

  String? checkQuantity(String? value) {
    final quantity = int.tryParse(value ?? '');
    if (quantity == null || quantity < 0) return 'Enter a whole number';
    return null;
  }

  void save() {
    if (!formKey.currentState!.validate()) return;

    final inventory = context.read<InventoryViewModel>();
    final name = nameController.text.trim();
    final price = double.parse(priceController.text);
    final quantity = int.parse(quantityController.text);

    if (isEditing) {
      inventory.updateProduct(
        widget.product!.id,
        name: name,
        price: price,
        quantity: quantity,
        supplier: selectedSupplier,
      );
    } else {
      inventory.addProduct(
        Product(
          id: const Uuid().v4(),
          name: name,
          sku: skuController.text.trim(),
          price: price,
          quantity: quantity,
          supplier: selectedSupplier,
          imageUrl: 'assets/product.png',
        ),
      );
    }
    Navigator.pop(context); // go back to the list
  }

  // A small helper so we don't repeat the same TextFormField 4 times.
  Widget input(
    String label,
    TextEditingController controller,
    String? Function(String?) validator, {
    bool isNumber = false,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        validator: validator,
        enabled: enabled,
        keyboardType: isNumber
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final suppliers = context.watch<InventoryViewModel>().suppliers;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add Product'),
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              input('Product name', nameController, checkName),
              input('SKU', skuController, checkSku, enabled: !isEditing),
              input('Price', priceController, checkPrice, isNumber: true),
              input('Quantity', quantityController, checkQuantity, isNumber: true),

              // This links the product to a supplier.
              DropdownButtonFormField<Supplier>(
                initialValue: selectedSupplier,
                decoration: const InputDecoration(
                  labelText: 'Supplier',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final supplier in suppliers)
                    DropdownMenuItem(value: supplier, child: Text(supplier.name)),
                ],
                onChanged: (value) => selectedSupplier = value,
                validator: (value) =>
                    value == null ? 'Please choose a supplier' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                ),
                child: const Text('Save Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
