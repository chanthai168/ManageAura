import 'package:flutter/material.dart';
import 'package:manage_aura/features/home/view/greeting_header.dart';
import 'package:manage_aura/features/home/view/today_summary_card.dart';
import 'package:manage_aura/features/home/view/transaction_tile.dart';
import 'package:manage_aura/features/home/view_model/home_view_model.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final recent = vm.recentTransactions;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => vm.refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              // Greeting Header
              GreetingHeader(
                greeting: vm.greeting,
                shopName: vm.shopName,
              ),
              const SizedBox(height: 20),

              // Today's Sales Summary Card
              TodaySummaryCard(
                salesAmount: vm.todaySalesAmount,
                completedSales: vm.todayCompletedSales,
                unitsSold: vm.todayUnitsSold,
                totalProducts: vm.totalProducts,
                totalUnitsInStock: vm.totalUnitsInStock,
              ),
              const SizedBox(height: 28),

              // Recent Transaction Section
              const Text(
                'Recent transaction',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),

              if (recent.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    'No recent transactions yet',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                )
              else
                ...recent.map(
                  (tx) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TransactionTile(
                      transaction: tx,
                      productName: vm.productNameFor(tx.productId),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
