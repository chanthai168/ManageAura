import 'package:flutter/material.dart';
import 'package:manage_aura/features/home/view_model/home_view_model.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => vm.refresh(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _TodaySummaryCard(
              salesAmount: vm.todaySalesAmount,
              completedSales: vm.todayCompletedSales,
              unitsSold: vm.todayUnitsSold,
              totalProducts: vm.totalProducts,
              totalUnitsInStock: vm.totalUnitsInStock,
            ),
          ],
        ),
      ),
    );
  }
}

class _TodaySummaryCard extends StatelessWidget {
  final double salesAmount;
  final int completedSales;
  final int unitsSold;
  final int totalProducts;
  final int totalUnitsInStock;

  const _TodaySummaryCard({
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
        color: const Color(0xFF830D8E), // Purple from screenshot (or Colors.blue)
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
                child: _InnerStatBox(
                  label: 'Products',
                  value: '$totalProducts',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InnerStatBox(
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

class _InnerStatBox extends StatelessWidget {
  final String label;
  final String value;

  const _InnerStatBox({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}