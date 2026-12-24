import 'package:flutter/material.dart';
import 'package:manage_aura/features/transaction/view_model/transaction_view_model.dart';
import 'package:manage_aura/model/enums.dart';
import 'package:manage_aura/model/stock_transaction.dart';
import 'package:provider/provider.dart';

class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key});

  String _typeName(TransactionType type) {
    if (type == TransactionType.stockIn) return 'Stock in';
    if (type == TransactionType.stockOut) return 'Stock out';
    return 'Adjust';
  }

  Color _typeColor(TransactionType type) {
    if (type == TransactionType.stockIn) return Colors.green;
    if (type == TransactionType.stockOut) return Colors.red;
    return Colors.blue;
  }

  IconData _typeIcon(TransactionType type) {
    if (type == TransactionType.stockIn) return Icons.inventory_2_outlined;
    if (type == TransactionType.stockOut) return Icons.outbound_outlined;
    return Icons.tune;
  }

  Widget _filterButton(
    BuildContext context,
    TransactionViewModel vm,
    String label,
    TransactionType? type,
  ) {
    final icon = type == null ? Icons.grid_view_outlined : _typeIcon(type);
    final selected = vm.selectedType == type;
    final color = type == null
        ? (selected ? Colors.blue : Colors.grey)
        : (selected ? _typeColor(type) : Colors.grey);

    return FilledButton.icon(
      onPressed: () => vm.selectType(type),
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: selected ? Colors.blue : Colors.grey.shade200, 
        foregroundColor: selected ? Colors.white : color,
      ),
    );
  }

  void _showDetails(
    BuildContext context,
    String name,
    StockTransaction transaction,
  ) {
    final date = transaction.date;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
      title: Text(name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildInfoRow('Type:', _typeName(transaction.type)),
          const SizedBox(height: 8),
          _buildInfoRow('Quantity:', '${transaction.quantity}'),
          const SizedBox(height: 8),
          _buildInfoRow('Date:', '${date.day}/${date.month}/${date.year}'),
          const SizedBox(height: 8),
          _buildInfoRow('Note:', transaction.note.isEmpty ? 'No note' : transaction.note),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close', style: TextStyle(color: Colors.blue)),
        ),
      ],
    ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 16), // Minimum gap if the note is long
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransactionViewModel>();
    final transactions = vm.transactions;

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: Column(
        children: [
          Card(
            elevation: 0,
            color: const Color.fromARGB(52, 255, 216, 59),
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final type in TransactionType.values)
                    Column(
                      children: [
                        Icon(_typeIcon(type), color: _typeColor(type)),
                        const SizedBox(height: 4),
                        Text(_typeName(type)),
                        Text(
                          '${vm.countFor(type)}',
                          style: TextStyle(
                            fontSize: 22,
                            color: _typeColor(type),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _filterButton(context, vm, 'All', null),
              for (final type in TransactionType.values)
                _filterButton(context, vm, _typeName(type), type),
            ],
          ),
          Expanded(
            child: transactions.isEmpty
                ? const Center(child: Text('No transactions found'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: transactions.length,
                    
                    itemBuilder: (context, index) {
                      final transaction = transactions[index];
                      final name = vm.productName(transaction.productId);
                      final color = _typeColor(transaction.type);

                      return Card(
                        elevation: 0,
                        child: ListTile(
                          onTap: () => _showDetails(context, name, transaction),
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.15),
                            foregroundColor: color,
                            child: Icon(_typeIcon(transaction.type)),
                          ),
                          title: Text(name),
                          subtitle: Text(
                            _typeName(transaction.type),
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
