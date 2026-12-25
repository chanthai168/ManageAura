import 'package:flutter/material.dart';
import 'package:manage_aura/features/home/view/inner_state_box.dart';

class TodaySummaryCard extends StatelessWidget {
  final double salesAmount;
  final int completedSales;
  final int unitsSold;
  final int totalProducts;
  final int totalUnitsInStock;

  const TodaySummaryCard({
    super.key,
    required this.salesAmount,
    required this.completedSales,
    required this.unitsSold,
    required this.totalProducts,
    required this.totalUnitsInStock,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [const Color.fromARGB(255, 4, 4, 4),const Color.fromARGB(255, 83, 83, 83)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Today's sales",
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '\$${salesAmount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$completedSales completed sales · $unitsSold units sold',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: InnerStatBox(
                  label: 'Products',
                  value: '$totalProducts',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InnerStatBox(
                  label: 'Units in stock',
                  value: '$totalUnitsInStock',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}