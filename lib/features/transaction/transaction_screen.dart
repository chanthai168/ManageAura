import 'package:flutter/material.dart';
import 'package:manage_aura/features/transaction/add_transaction.dart';
import 'package:manage_aura/model/enums.dart';
import 'package:manage_aura/model/stock_transaction.dart';
import 'package:manage_aura/service/stock_service.dart';
import 'package:provider/provider.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  TransactionType? selected; // null = All

  String typeName(TransactionType type) {
    if (type == TransactionType.stockIn) return 'Stock in';
    if (type == TransactionType.stockOut) return 'Stock out';
    return 'Adjust';
  }

  Color typeColor(TransactionType type) {
    if (type == TransactionType.stockIn) return Colors.green;
    if (type == TransactionType.stockOut) return Colors.red;
    return Colors.blue;
  }

  IconData typeIcon(TransactionType type) {
    if (type == TransactionType.stockIn) return Icons.inventory_2_outlined;
    if (type == TransactionType.stockOut) return Icons.outbound_outlined;
    return Icons.tune;
  }

  Widget filterButton(String label, TransactionType? type) {
    final icon = type == null ? Icons.grid_view_outlined : typeIcon(type);
    final color = type == null
        ? (selected == null ? Colors.blue : Colors.grey)
        : (selected == type ? typeColor(type) : Colors.grey);

    return TextButton.icon(
      onPressed: () => setState(() => selected = type),
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: TextStyle(
          color: color,
        ),
      ),
      style: TextButton.styleFrom(foregroundColor: color),
    );
  }

  void showDetails(String name, StockTransaction transaction) {
    final date = transaction.date;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(name),
        content: Text(
          'Type: ${typeName(transaction.type)}\n'
          'Quantity: ${transaction.quantity}\n'
          'Date: ${date.day}/${date.month}/${date.year}\n'
          'Note: ${transaction.note.isEmpty ? 'No note' : transaction.note}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockService>();
    final all = stock.getTransactions();
    final transactions =
        all.where((t) => selected == null || t.type == selected).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Transaction'),
      ),
      body: Column(
        children: [
          // Summary card
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final type in TransactionType.values)
                    Column(
                      children: [
                        Icon(typeIcon(type), color: typeColor(type)),
                        const SizedBox(height: 4),
                        Text(typeName(type)),
                        Text(
                          '${all.where((t) => t.type == type).length}',
                          style: TextStyle(fontSize: 22, color: typeColor(type)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          // Filter buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              filterButton('All', null),
              for (final type in TransactionType.values)
                filterButton(typeName(type), type),
            ],
          ),
          // History
          Expanded(
            child: transactions.isEmpty
                ? const Center(child: Text('No transactions found'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final transaction = transactions[index];
                      final matches = stock.shop.products
                          .where((p) => p.id == transaction.productId)
                          .toList();
                      final name = matches.isEmpty
                          ? 'Unknown product'
                          : matches.first.name;
                      final color = typeColor(transaction.type);

                      return Card(
                        child: ListTile(
                          onTap: () => showDetails(name, transaction),
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.15),
                            foregroundColor: color,
                            child: Icon(typeIcon(transaction.type)),
                          ),
                          title: Text(name),
                          subtitle: Text(
                            typeName(transaction.type),
                            style: TextStyle(color: color),
                          ),
                          trailing: Text(
                            '${transaction.quantity}',
                            style: TextStyle(fontSize: 18, color: color),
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