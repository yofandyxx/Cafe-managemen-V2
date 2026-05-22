import 'package:flutter/material.dart';
import 'package:scms_pro/core/database/database_helper.dart';
import 'package:scms_pro/core/theme/colors.dart';
import 'package:scms_pro/models/table_model.dart';
import 'package:scms_pro/widgets/custom_button.dart';
import 'package:scms_pro/widgets/custom_textfield.dart';

class TableScreen extends StatefulWidget {
  const TableScreen({super.key});

  @override
  State<TableScreen> createState() => _TableScreenState();
}

class _TableScreenState extends State<TableScreen> {
  List<TableCafe> _tables = [];
  final _formKey = GlobalKey<FormState>();
  final _tableNumberController = TextEditingController();
  bool _isEditing = false;
  int? _editingId;

  @override
  void initState() {
    super.initState();
    _loadTables();
  }

  Future<void> _loadTables() async {
    final db = DatabaseHelper();
    final data = await db.query('tables_cafe');
    if (!mounted) return;
    setState(() {
      _tables = data.map((e) => TableCafe.fromMap(e)).toList();
    });
  }

  Future<void> _saveTable() async {
    if (!_formKey.currentState!.validate()) return;

    final db = DatabaseHelper();
    final table = TableCafe(
      id: _editingId,
      tableNumber: _tableNumberController.text,
      status: 'empty',
    );

    final wasEditing = _isEditing;
    if (_isEditing) {
      await db.update('tables_cafe', table.toMap(), _editingId!);
    } else {
      await db.insert('tables_cafe', table.toMap());
    }

    if (!mounted) return;
    _resetForm();
    await _loadTables();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(wasEditing ? 'Meja diperbarui' : 'Meja ditambahkan'),
      ),
    );
  }

  Future<void> _updateStatus(TableCafe table, String newStatus) async {
    final db = DatabaseHelper();
    table.status = newStatus;
    await db.update('tables_cafe', table.toMap(), table.id!);
    await _loadTables();
  }

  Future<void> _deleteTable(int id) async {
    final db = DatabaseHelper();
    await db.delete('tables_cafe', id);
    await _loadTables();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Meja dihapus')),
    );
  }

  void _editTable(TableCafe table) {
    setState(() {
      _isEditing = true;
      _editingId = table.id;
      _tableNumberController.text = table.tableNumber;
    });
  }

  void _resetForm() {
    setState(() {
      _isEditing = false;
      _editingId = null;
      _tableNumberController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Meja')),
      body: Column(
        children: [
          // Add/Edit Form
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkCard
                  : Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: '',
                      hint: 'Nomor Meja',
                      controller: _tableNumberController,
                      validator: (v) => v!.isEmpty ? 'Harus diisi' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  CustomButton(
                    text: _isEditing ? 'Update' : 'Tambah',
                    onPressed: _saveTable,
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
          // Tables Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _tables.length,
              itemBuilder: (context, index) {
                final table = _tables[index];
                return GestureDetector(
                  onLongPress: () => _showOptionsDialog(table),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: table.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: table.statusColor,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.table_restaurant,
                          size: 50,
                          color: table.statusColor,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          table.tableNumber,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: table.statusColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            table.statusText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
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

  void _showOptionsDialog(TableCafe table) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              table.tableNumber,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildOptionButton('Kosong', Icons.check_circle, Colors.green,
                () async {
              Navigator.pop(context);
              await _updateStatus(table, 'empty');
            }),
            _buildOptionButton('Digunakan', Icons.restaurant, Colors.orange,
                () async {
              Navigator.pop(context);
              await _updateStatus(table, 'used');
            }),
            _buildOptionButton('Reserved', Icons.event_seat, Colors.red,
                () async {
              Navigator.pop(context);
              await _updateStatus(table, 'reserved');
            }),
            const Divider(height: 20),
            _buildOptionButton('Edit', Icons.edit, AppColors.navy, () {
              Navigator.pop(context);
              _editTable(table);
            }),
            _buildOptionButton('Hapus', Icons.delete, Colors.red, () {
              Navigator.pop(context);
              _deleteTable(table.id!);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(text),
      onTap: onTap,
    );
  }

  @override
  void dispose() {
    _tableNumberController.dispose();
    super.dispose();
  }
}
