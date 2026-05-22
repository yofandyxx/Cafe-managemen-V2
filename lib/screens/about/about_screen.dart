import 'package:flutter/material.dart';
import 'package:scms_pro/core/theme/colors.dart';
import 'package:scms_pro/widgets/custom_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.emerald,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: AppColors.emerald.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.coffee,
              size: 50,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'SCMS PRO',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Smart Cafe Management System',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 32),
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Tentang Aplikasi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 12),
                Text(
                  'SCMS PRO adalah sistem manajemen cafe modern yang dirancang untuk membantu pengelolaan bisnis cafe secara profesional.',
                ),
                SizedBox(height: 12),
                Text(
                  'Fitur utama meliputi:',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                BulletPoint(text: 'Multi User Login (Admin & Kasir)'),
                BulletPoint(text: 'Sistem POS Professional'),
                BulletPoint(text: 'Manajemen Produk & Kategori'),
                BulletPoint(text: 'Manajemen Meja'),
                BulletPoint(text: 'Dashboard Analytics & Grafik'),
                BulletPoint(text: 'Export Laporan PDF'),
                BulletPoint(text: 'Dark Mode Support'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Teknologi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 12),
                BulletPoint(text: 'Flutter Framework'),
                BulletPoint(text: 'SQLite Database'),
                BulletPoint(text: 'Provider State Management'),
                BulletPoint(text: 'FL Chart for Analytics'),
                BulletPoint(text: 'PDF Generation'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Informasi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 12),
                Text('Versi: 1.0.0'),
                Text('Developer: SCMS Team'),
                Text('Lisensi: Pro Edition'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '© 2024 SCMS PRO - All Rights Reserved',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

class BulletPoint extends StatelessWidget {
  final String text;
  const BulletPoint({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: AppColors.emerald)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}