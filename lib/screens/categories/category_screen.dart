import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scms_pro/core/theme/colors.dart';
import 'package:scms_pro/models/category_model.dart';
import 'package:scms_pro/providers/product_provider.dart';
import 'package:scms_pro/widgets/custom_card.dart';
import 'package:scms_pro/widgets/custom_button.dart';
import 'package:scms_pro/widgets/custom_textfield.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _colorController = TextEditingController();
  final _iconController = TextEditingController();
  bool _isEditing = false;
  int? _editingId;

  final List<String> _availableIcons = [
    '☕',
    '🥤',
    '🍟',
    '🍰',
    '🍕',
    '🥗',
    '🍜',
    '🍚',
    '🍣',
    '🍦'
  ];
  final List<Color> _availableColors = [
    AppColors.emerald,
    AppColors.navy,
    Colors.orange,
    Colors.pink,
    Colors.purple,
    Colors.teal,
    Colors.indigo,
    Colors.amber,
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Provider.of<ProductProvider>(context, listen: false).loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Kategori')),
      body: Column(
        children: [
          // Form
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkCard
                  : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    label: 'Nama Kategori',
                    controller: _nameController,
                    validator: (v) => v!.isEmpty ? 'Harus diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Icon'),
                            const SizedBox(height: 8),
                            Container(
                              height: 50,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: AppColors.softGrey,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _iconController.text.isEmpty
                                      ? null
                                      : _iconController.text,
                                  hint: const Text('Pilih icon'),
                                  items: _availableIcons.map((icon) {
                                    return DropdownMenuItem(
                                      value: icon,
                                      child: Text(
                                        icon,
                                        style: const TextStyle(fontSize: 24),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _iconController.text = value!;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Warna'),
                            const SizedBox(height: 8),
                            Container(
                              height: 50,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: AppColors.softGrey,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<Color>(
                                  value: _selectedColor,
                                  hint: const Text('Pilih warna'),
                                  items: _availableColors.map((color) {
                                    return DropdownMenuItem(
                                      value: color,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: color,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(_formatColorLabel(color)),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _colorController.text =
                                          _colorToStorage(value!);
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: _isEditing ? 'UPDATE' : 'SIMPAN',
                    onPressed: _saveCategory,
                  ),
                  if (_isEditing)
                    TextButton(
                      onPressed: _resetForm,
                      child: const Text('Batal'),
                    ),
                ],
              ),
            ),
          ),
          // List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: productProvider.categories.length,
              itemBuilder: (context, index) {
                final category = productProvider.categories[index];
                return CustomCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _parseColor(category.color),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            category.icon,
                            style: const TextStyle(fontSize: 28),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          category.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: AppColors.navy),
                        onPressed: () => _editCategory(category),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteCategory(category),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCategory() async {
    if (!_formKey.currentState!.validate()) return;
    if (_iconController.text.isEmpty || _colorController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Icon dan warna kategori harus dipilih')),
      );
      return;
    }

    final wasEditing = _isEditing;
    final category = Category(
      id: _editingId,
      name: _nameController.text,
      color: _colorController.text,
      icon: _iconController.text,
    );

    final provider = Provider.of<ProductProvider>(context, listen: false);
    if (_isEditing) {
      await provider.updateCategory(category);
    } else {
      await provider.addCategory(category);
    }

    if (!mounted) return;
    _resetForm();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(wasEditing ? 'Kategori diperbarui' : 'Kategori ditambahkan'),
      ),
    );
  }

  void _editCategory(Category category) {
    setState(() {
      _isEditing = true;
      _editingId = category.id;
      _nameController.text = category.name;
      _colorController.text = category.color;
      _iconController.text = category.icon;
    });
  }

  void _resetForm() {
    setState(() {
      _isEditing = false;
      _editingId = null;
      _nameController.clear();
      _colorController.clear();
      _iconController.clear();
    });
  }

  void _deleteCategory(Category category) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kategori'),
        content: Text('Yakin ingin menghapus ${category.name}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);
              try {
                await Provider.of<ProductProvider>(context, listen: false)
                    .deleteCategory(category.id!);
              } catch (e) {
                if (!mounted) return;
                navigator.pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'Kategori tidak bisa dihapus: ${e.toString()}',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              if (!mounted) return;
              navigator.pop();
              messenger.showSnackBar(
                const SnackBar(content: Text('Kategori dihapus')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Color? get _selectedColor {
    if (_colorController.text.isEmpty) return null;
    return _parseColor(_colorController.text);
  }

  Color _parseColor(String value) {
    final normalized = value.replaceFirst('#', '').toUpperCase();
    final argb = normalized.length == 6 ? 'FF$normalized' : normalized;
    return Color(int.tryParse(argb, radix: 16) ?? AppColors.emerald.toARGB32());
  }

  String _colorToStorage(Color color) {
    return color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
  }

  String _formatColorLabel(Color color) {
    return '#${_colorToStorage(color).substring(2)}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _colorController.dispose();
    _iconController.dispose();
    super.dispose();
  }
}
