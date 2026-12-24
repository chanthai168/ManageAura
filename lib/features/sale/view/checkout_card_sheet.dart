import 'package:flutter/material.dart';
import 'package:manage_aura/features/sale/view_model/sale_view_model.dart';
import 'package:provider/provider.dart';

class CartCheckoutSheet extends StatelessWidget {
  const CartCheckoutSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SaleViewModel>();
    final items = vm.cartItems;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16,vertical: 16),
      child: Column(

        children: [
          Row(
            children: [
              Text(
                'Order Summary (${vm.totalItems})',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const Spacer(),

              TextButton(
                onPressed: () {
                  vm.clearCart();
                  Navigator.pop(context);
                },
                child: const Text('Clear all', style: TextStyle(
                  color: Colors.red,
                ),),
              ),
            ],
          ),
          
          const Divider(),

          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Text('Your cart is empty'),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: items.length,

                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.product.name),

                    subtitle: Text(
                      '\$${item.product.price.toStringAsFixed(2)} each · \$${item.subtotal.toStringAsFixed(2)}',
                    ),
                    
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () =>
                              vm.decrementQuantity(item.product.id),
                        ),
                        Text(
                          '${item.quantity}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () =>
                              vm.incrementQuantity(item.product.id),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          const Divider(),
          
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Text(
                  '\$${vm.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Cancel and Confirm Button
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color.fromARGB(89, 241, 209, 197),
                          foregroundColor: const Color.fromARGB(255, 230, 9, 9),
                          padding: const EdgeInsets.symmetric(vertical: 24),
                        ),
                        child: const Text('Cancel', style: TextStyle(fontSize: 18),),
                      ),
                    ),
                    const SizedBox(width: 12),
                
                    Expanded(
                      flex: 6,
                      child: ElevatedButton(
                        onPressed: vm.isCartEmpty
                            ? null
                            : () {
                                final total = vm.totalAmount;
                                final ok = vm.checkout();
                                Navigator.pop(context);
                                if (ok) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Checkout complete (\$${total.toStringAsFixed(2)})',
                                      ),
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.blue,
                          disabledForegroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 24),
                        ),
                        child: const Text('Confirm Sale', style: TextStyle(fontSize:16),),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}