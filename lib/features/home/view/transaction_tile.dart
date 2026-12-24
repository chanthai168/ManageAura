import 'package:flutter/material.dart';
import 'package:manage_aura/model/enums.dart';
import 'package:manage_aura/model/stock_transaction.dart';

class TransactionTile extends StatelessWidget {
  final StockTransaction transaction;
  final String productName;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.productName,
  });

  @override
  Widget build(BuildContext context) {
    final (label, color, bgColor, icon) = switch (transaction.type) {
      TransactionType.stockIn => (
          'Stock in',
          const Color(0xFF4CAF50),
          const Color(0xFFE8F5E9),
          Icons.inventory_2_outlined,
        ),
      TransactionType.adjust => (
          'Adjust',
          const Color(0xFF2196F3),
          const Color(0xFFE3F2FD),
          Icons.tune,
        ),
      TransactionType.stockOut => (
          'Stock out',
          const Color(0xFFF44336),
          const Color(0xFFFFEBEE),
          Icons.outbound_outlined,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color.fromARGB(186, 238, 238, 238)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: bgColor,
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 60,
            decoration: BoxDecoration(
              color: const Color.fromARGB(47, 158, 158, 158),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 16),
              child: Text(
                '${transaction.quantity}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}