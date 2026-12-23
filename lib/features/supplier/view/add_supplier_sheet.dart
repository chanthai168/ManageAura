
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

    String email = _emailController.text.trim();
    String phone = _phoneController.text.trim();

    if (email != "" && !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(email)) {
      return; 
    }

    if (phone != "" && !RegExp(r'^\+?[0-9]{7,15}$').hasMatch(phone)) {
      return; 
    }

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