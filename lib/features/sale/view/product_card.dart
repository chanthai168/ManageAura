
import 'package:flutter/material.dart';
import 'package:manage_aura/model/enums.dart';
import 'package:manage_aura/model/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final int inCartQty;
  final VoidCallback onAdd;

  const ProductCard({
    super.key,
    required this.product,
    required this.inCartQty,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = product.status == StockStatus.outOfStock;
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 12,
      color: const Color.fromARGB(255, 251, 243, 249),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),

      child: InkWell(
        onTap: isOutOfStock ? null : onAdd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image + In-cart badge
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: colors.surfaceContainerLow,
                    child: (product.imageUrl != null &&
                            product.imageUrl!.isNotEmpty)
                        ? Image.asset(
                            product.imageUrl!,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.inventory_2_outlined, size: 40),
                  ),
                  
                  if (inCartQty > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        child: Text(
                          '$inCartQty',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  
                  if (isOutOfStock)
                    Container(
                      color: Colors.black54,
                      alignment: Alignment.center,
                      child: const Text(
                        'Out of Stock',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Details
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    'SKU: ${product.sku} · Stock: ${product.quantity}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),

                  const SizedBox(height: 6),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 18,
                        ),
                      ),
                      
                      Container(
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(55, 158, 158, 158),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child:Icon(
                            Icons.add,
                            size: 30,
                            color: isOutOfStock ? Colors.grey : const Color.fromARGB(97, 36, 36, 36),
                          ),
                      )

                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}