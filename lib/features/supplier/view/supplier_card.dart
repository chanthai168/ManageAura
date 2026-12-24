import 'package:flutter/material.dart';
import 'package:manage_aura/model/supplier.dart';

class SupplierCard extends StatelessWidget {
  final Supplier supplier;
  final int productCount;

  const SupplierCard({
    super.key,
    required this.supplier,
    required this.productCount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Colors.green.withValues(alpha: 0.12),
              foregroundColor: Colors.green,
              child: Text(
                supplier.name.isNotEmpty
                    ? supplier.name[0].toUpperCase()
                    : '?',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          supplier.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$productCount linked product${productCount == 1 ? '' : 's'}',
                          style: TextStyle(
                                  fontSize: 12,
                                  color: productCount > 0
                                      ? Colors.blue.shade700
                                      : const Color.fromARGB(255, 102, 101, 101),
                                  fontWeight: FontWeight.w500,
                                ),
                            ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 6),
                  
                  if (supplier.phone.isNotEmpty)
                    Row(
                      children: [
                        Icon(Icons.phone_outlined,
                            size: 15, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(
                          supplier.phone,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                  
                  if (supplier.email.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.email_outlined,
                            size: 15, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            supplier.email,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
