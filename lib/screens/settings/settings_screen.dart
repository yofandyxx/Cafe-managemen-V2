import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scms_pro/core/theme/colors.dart';
import 'package:scms_pro/providers/theme_provider.dart';
import 'package:scms_pro/providers/cart_provider.dart';
import 'package:scms_pro/widgets/custom_card.dart';
import 'package:scms_pro/widgets/custom_button.dart';
import 'package:scms_pro/widgets/custom_textfield.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _cafeNameController = TextEditingController();
  final _taxController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _cafeNameController.text = prefs.getString('cafeName') ?? 'SCMS Cafe';
      _taxController.text = prefs.getInt('defaultTax')?.toString() ?? '10';
    });
  }

  Future<void> _saveSettings() async {
    final taxPercent = int.tryParse(_taxController.text);
    if (taxPercent == null || taxPercent < 0 || taxPercent > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pajak harus berupa angka 0-100')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cafeName', _cafeNameController.text);
    await prefs.setInt('defaultTax', taxPercent);

    if (!mounted) return;

    // Update tax in cart provider
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.setTaxPercent(taxPercent);

    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengaturan disimpan')),
    );
  }

  Future<void> _backupDatabase() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Backup database berhasil (demo)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tampilan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Mode Gelap'),
                    subtitle: const Text('Aktifkan tema gelap'),
                    value: themeProvider.isDarkMode,
                    onChanged: (_) => themeProvider.toggleTheme(),
                    activeColor: AppColors.emerald,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Cafe',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Nama Cafe',
                    controller: _cafeNameController,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Pajak Default (%)',
                    controller: _taxController,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'SIMPAN PENGATURAN',
                    onPressed: _isLoading ? null : _saveSettings,
                    isLoading: _isLoading,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data & Backup',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: 'BACKUP DATABASE',
                    onPressed: _backupDatabase,
                    isOutlined: true,
                    icon: Icons.backup,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mata Uang',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  const Text('IDR - Rupiah Indonesia'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cafeNameController.dispose();
    _taxController.dispose();
    super.dispose();
  }
}
