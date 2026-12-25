import 'package:flutter/material.dart';
import 'package:manage_aura/features/inventory/view/add_product_screen.dart';
import 'package:manage_aura/features/inventory/view_model/inventory_view_model.dart';
import 'package:manage_aura/features/sale/view_model/sale_view_model.dart';
import 'package:manage_aura/model/product.dart';
import 'package:provider/provider.dart';

// Stateful, because the search text changes while the user types.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  // Navigation: open the form. No product means "add", a product means "edit".
  void openForm([Product? product]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddProductScreen(product: product)),
    );
  }

  // Modal: ask before deleting.
  void confirmDelete(Product product) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color:Colors.blue),),
          ),

          TextButton(
            onPressed: () {
              context.read<SaleViewModel>().removeFromCart(product.id);
              context.read<InventoryViewModel>().deleteProduct(product.id);
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryViewModel>();
    final products = inventory.products;

    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openForm(),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),

      body: Column(
        children: [
          // Search bar (same look as Sale and Supplier)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: inventory.updateSearchQuery,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color.fromARGB(255, 215, 214, 214),
                hintText: 'Search product or SKU...',
                prefixIcon: const Icon(Icons.search, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Product list
          Expanded(
            child: products.isEmpty
                ? const Center(child: Text('No products found'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final supplierName =
                          product.supplier?.name ?? 'No supplier';

                      return Dismissible(
                        key: ValueKey(product.id),
                        direction: DismissDirection.endToStart,
                        
                        background: Container(
                          margin: const EdgeInsets.all(4),
                          padding: const EdgeInsets.only(right: 20),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(143, 245, 202, 199),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.delete, color: Colors.red),
                        ),

                        confirmDismiss: (direction) async {
                          confirmDelete(product);
                          return false;
                        },

                        child: Card(
                          elevation: 0,
                          child: ListTile(
                            onTap: () => openForm(product),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                product.imageUrl ?? '',
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.inventory_2_outlined),
                              ),
                            ),
                            title: Text(product.name),
                            subtitle: Text(
                              'SKU: ${product.sku}\n'
                              'Supplier: $supplierName\n'
                              '\$${product.price.toStringAsFixed(2)} · Stock: ${product.quantity}',
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red,),
                              onPressed: () => confirmDelete(product),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
