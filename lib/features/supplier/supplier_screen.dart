import 'package:flutter/material.dart';
import 'package:manage_aura/features/supplier/view/add_supplier_sheet.dart';
import 'package:manage_aura/features/supplier/view/supplier_card.dart';
import 'package:manage_aura/features/supplier/view_model/supplier_view_model.dart';
import 'package:provider/provider.dart';

class SupplierScreen extends StatelessWidget {
  const SupplierScreen({super.key});

  void _showAddSupplierSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddSupplierSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SupplierViewModel>();
    final suppliers = vm.suppliers;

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Supplier'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSupplierSheet(context),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        label: const Text('Add Supplier'),
        extendedPadding: const EdgeInsets.all(24),
      ),
      
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: vm.updateSearchQuery,
              textAlignVertical: TextAlignVertical.center, 
              
              decoration: InputDecoration(
                filled: true,
                hintText: 'Search Supplier...',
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

          // Pill Filter Row

          // Supplier List
          Expanded(
            child: suppliers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_shipping_outlined,
                          size: 48,
                          color: Colors.blue.withValues(alpha: 0.4),
                        ),
                        const SizedBox(height: 8),
                        const Text('No suppliers found'),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: suppliers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final supplier = suppliers[index];
                      final productCount = vm.productCountFor(supplier.id);
                      return SupplierCard(
                        supplier: supplier,
                        productCount: productCount,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
