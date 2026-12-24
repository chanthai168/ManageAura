import 'package:flutter/material.dart';
import 'package:manage_aura/features/sale/view_model/sale_view_model.dart';
import 'package:manage_aura/features/sale/view/checkout_card_sheet.dart';
import 'package:manage_aura/features/sale/view/product_card.dart';
import 'package:provider/provider.dart';

class SaleScreen extends StatelessWidget {
  const SaleScreen({super.key});

  void _showCartSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const CartCheckoutSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SaleViewModel>();

    // Show error feedback if stock limit is reached
    if (vm.errorMessage != null) {
      final msg = vm.errorMessage!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
        vm.clearError();
      });
    }

    final products = vm.products;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sale'),
        actions: [
          
          if (!vm.isCartEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: FilledButton.icon(
                  onPressed: () => vm.clearCart(),
                  icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                  label: const Text('Clear', style: TextStyle(color: Colors.red)),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color.fromARGB(81, 158, 158, 158),
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
            ),
        ],
      ),
      
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              onChanged: vm.updateSearchQuery,
              textAlignVertical: TextAlignVertical.center, 
              
              decoration: InputDecoration(
                filled: true,
                hintText: 'Search product or SKU...',
                hintStyle: const TextStyle(color: Color.fromARGB(196, 75, 75, 75)),
                isDense: true,
                contentPadding: EdgeInsets.all(16),
                fillColor: const Color.fromARGB(255, 215, 214, 214),
                
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24), 
                  borderSide: BorderSide.none,
                ),
                
                prefixIconConstraints: BoxConstraints(
                  minWidth: 32,
                  minHeight: 20, // 2. Prevents the 48px default minHeight from misaligning it
                ),
                prefixIcon: Padding(
                  padding: EdgeInsets.only(left: 8, right: 4),
                  child: Icon(Icons.search, size: 20, color: Color.fromARGB(196, 75, 75, 75),),
                ),
              ),
            ),
          ),

          // Product Grid
          Expanded(
            child: products.isEmpty
                ? const Center(child: Text('No products found'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final inCartQty = vm.quantityInCart(product.id);
                      return ProductCard(
                        product: product,
                        inCartQty: inCartQty,
                        onAdd: () => vm.addToCart(product),
                      );
                    },
                  ),
          ),

          // Sticky Checkout Bar
          if (!vm.isCartEmpty)
            SafeArea(
              top: false,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                ),

                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${vm.totalItems} item${vm.totalItems == 1 ? '' : 's'}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '\$${vm.totalAmount.toStringAsFixed(2)}',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Spacer(),

                    ElevatedButton.icon(
                      onPressed: () => _showCartSheet(context),
                      icon: const Icon(Icons.shopping_cart_checkout),
                      label: const Text('Checkout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.all(24),
                      ),
                    ),

                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

