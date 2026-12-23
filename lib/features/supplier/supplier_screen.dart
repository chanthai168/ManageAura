import 'package:flutter/material.dart';
import 'package:manage_aura/features/supplier/view_model/supplier_view_model.dart';
import 'package:provider/provider.dart';
import 'package:manage_aura/model/supplier.dart';

class SupplierScreen extends StatelessWidget {
  const SupplierScreen({super.key});

  void _showAddSupplierSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddSupplierSheet(),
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
                      return _SupplierCard(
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


class _SupplierCard extends StatelessWidget {
  final Supplier supplier;
  final int productCount;

  const _SupplierCard({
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
              backgroundColor: Colors.orange.withValues(alpha: 0.12),
              foregroundColor: Colors.orange,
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
                          color: Colors.blue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$productCount linked product${productCount == 1 ? '' : 's'}',
                          style: TextStyle(
                                  fontSize: 12,
                                  color: productCount > 0
                                      ? Colors.blue.shade700
                                      : Colors.grey.shade500,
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

class _AddSupplierSheet extends StatefulWidget {
  const _AddSupplierSheet();

  @override
  State<_AddSupplierSheet> createState() => _AddSupplierSheetState();
}

class _AddSupplierSheetState extends State<_AddSupplierSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<SupplierViewModel>();
    final ok = vm.addSupplier(
      name: _nameController.text,
      phone: _phoneController.text,
      email: _emailController.text,
    );

    if (ok && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added supplier "${_nameController.text.trim()}"'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Add New Supplier',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Supplier Name *',
                  hintText: 'e.g. Angkor Wholesale',
                  prefixIcon: Icon(Icons.business_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  hintText: 'e.g. 012 345 678',
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'e.g. sales@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
              
                  ),
                  elevation: 2,
                ),
                child: const Text('Save Supplier'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}