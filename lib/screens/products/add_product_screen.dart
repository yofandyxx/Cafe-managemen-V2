import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scms_pro/models/product_model.dart';
import 'package:scms_pro/providers/product_provider.dart';
import 'package:scms_pro/widgets/custom_button.dart';
import 'package:scms_pro/widgets/custom_textfield.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceBuyController = TextEditingController();
  final _priceSellController = TextEditingController();
  final _stockController = TextEditingController();
  final _minStockController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  int? _selectedCategoryId;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Produk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                label: 'Nama Produk',
                hint: 'Contoh: Cappuccino',
                controller: _nameController,
                validator: (value) =>
                    value!.isEmpty ? 'Nama produk harus diisi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedCategoryId,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: productProvider.categories.map((category) {
                  return DropdownMenuItem(
                    value: category.id,
                    child: Text('${category.icon} ${category.name}'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategoryId = value;
                  });
                },
                validator: (value) => value == null ? 'Pilih kategori' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Harga Beli',
                      hint: '0',
                      controller: _priceBuyController,
                      keyboardType: TextInputType.number,
                      validator: _requiredNumber,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Harga Jual',
                      hint: '0',
                      controller: _priceSellController,
                      keyboardType: TextInputType.number,
                      validator: _requiredNumber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Stok',
                      hint: '0',
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      validator: _requiredNumber,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Stok Minimum',
                      hint: '5',
                      controller: _minStockController,
                      keyboardType: TextInputType.number,
                      validator: _requiredNumber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Barcode',
                hint: 'Masukkan barcode',
                controller: _barcodeController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Deskripsi',
                hint: 'Deskripsi produk',
                controller: _descriptionController,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'SIMPAN',
                onPressed: _isLoading ? null : _saveProduct,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final product = Product(
      name: _nameController.text,
      priceBuy: int.tryParse(_priceBuyController.text) ?? 0,
      priceSell: int.tryParse(_priceSellController.text) ?? 0,
      stock: int.tryParse(_stockController.text) ?? 0,
      minStock: int.tryParse(_minStockController.text) ?? 5,
      categoryId: _selectedCategoryId!,
      image: '',
      barcode: _barcodeController.text,
      description: _descriptionController.text,
    );

    await Provider.of<ProductProvider>(context, listen: false)
        .addProduct(product);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produk berhasil ditambahkan')),
    );
  }

  String? _requiredNumber(String? value) {
    if (value == null || value.isEmpty) return 'Harus diisi';
    if (int.tryParse(value) == null) return 'Harus berupa angka';
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceBuyController.dispose();
    _priceSellController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    _barcodeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
