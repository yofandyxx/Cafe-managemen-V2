import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scms_pro/models/product_model.dart';
import 'package:scms_pro/providers/product_provider.dart';
import 'package:scms_pro/widgets/custom_button.dart';
import 'package:scms_pro/widgets/custom_textfield.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;
  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceBuyController;
  late final TextEditingController _priceSellController;
  late final TextEditingController _stockController;
  late final TextEditingController _minStockController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _descriptionController;
  late int _selectedCategoryId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _priceBuyController =
        TextEditingController(text: widget.product.priceBuy.toString());
    _priceSellController =
        TextEditingController(text: widget.product.priceSell.toString());
    _stockController =
        TextEditingController(text: widget.product.stock.toString());
    _minStockController =
        TextEditingController(text: widget.product.minStock.toString());
    _barcodeController = TextEditingController(text: widget.product.barcode);
    _descriptionController =
        TextEditingController(text: widget.product.description);
    _selectedCategoryId = widget.product.categoryId;
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Produk')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                label: 'Nama Produk',
                controller: _nameController,
                validator: (v) => v!.isEmpty ? 'Harus diisi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedCategoryId,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: productProvider.categories.map((c) {
                  return DropdownMenuItem(
                    value: c.id,
                    child: Text('${c.icon} ${c.name}'),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedCategoryId = v!),
                validator: (v) => v == null ? 'Pilih kategori' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Harga Beli',
                      controller: _priceBuyController,
                      keyboardType: TextInputType.number,
                      validator: _requiredNumber,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Harga Jual',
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
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      validator: _requiredNumber,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Stok Min',
                      controller: _minStockController,
                      keyboardType: TextInputType.number,
                      validator: _requiredNumber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(label: 'Barcode', controller: _barcodeController),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Deskripsi',
                controller: _descriptionController,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'UPDATE',
                onPressed: _isLoading ? null : _updateProduct,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final updatedProduct = Product(
      id: widget.product.id,
      name: _nameController.text,
      priceBuy: int.parse(_priceBuyController.text),
      priceSell: int.parse(_priceSellController.text),
      stock: int.parse(_stockController.text),
      minStock: int.parse(_minStockController.text),
      categoryId: _selectedCategoryId,
      image: widget.product.image,
      barcode: _barcodeController.text,
      description: _descriptionController.text,
    );

    await Provider.of<ProductProvider>(context, listen: false)
        .updateProduct(updatedProduct);
    if (!mounted) return;

    setState(() => _isLoading = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produk diperbarui')),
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
