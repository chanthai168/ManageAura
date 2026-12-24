import 'package:flutter/material.dart';
import 'package:manage_aura/features/supplier/view_model/supplier_view_model.dart';
import 'package:provider/provider.dart';

class AddSupplierSheet extends StatefulWidget {
  const AddSupplierSheet({super.key});

  @override
  State<AddSupplierSheet> createState() => _AddSupplierSheetState();
}

class _AddSupplierSheetState extends State<AddSupplierSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  static final _emailRe = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,}$');
  static final _phoneRe = RegExp(r'^\+?[0-9]{7,15}$');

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
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Header (matches CartCheckoutSheet)
            Row(
              children: [
                Text(
                  'Add New Supplier',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 12),

            // Form fields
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
              validator: (v) {
                final phone = (v ?? '').trim();
                if (phone.isEmpty) return null; // optional
                if (!_phoneRe.hasMatch(phone)) {
                  return 'Enter a valid phone number (7–15 digits)';
                }
                return null;
              },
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
              validator: (v) {
                final email = (v ?? '').trim();
                if (email.isEmpty) return null; // optional
                if (!_emailRe.hasMatch(email)) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),

            const SizedBox(height: 8),

            // Cancel and Save Button (pinned to bottom, exact match to CartCheckoutSheet)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(context),
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                const Color.fromARGB(89, 241, 209, 197),
                            foregroundColor:
                                const Color.fromARGB(255, 230, 9, 9),
                            padding: const EdgeInsets.symmetric(vertical: 24),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),
                      
                      Expanded(
                        flex: 6,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 24),
                          ),
                          child: const Text(
                            'Save Supplier',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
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