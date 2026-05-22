import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scms_pro/core/theme/colors.dart';
import 'package:scms_pro/models/user_model.dart';
import 'package:scms_pro/providers/auth_provider.dart';
import 'package:scms_pro/providers/product_provider.dart';
import 'package:scms_pro/providers/transaction_provider.dart';
import 'package:scms_pro/screens/pos/pos_screen.dart';
import 'package:scms_pro/screens/products/product_screen.dart';
import 'package:scms_pro/screens/categories/category_screen.dart';
import 'package:scms_pro/screens/tables/table_screen.dart';
import 'package:scms_pro/screens/transactions/transaction_screen.dart';
import 'package:scms_pro/screens/analytics/analytics_screen.dart';
import 'package:scms_pro/screens/settings/settings_screen.dart';
import 'package:scms_pro/screens/about/about_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  User? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    debugPrint('📱 [DASHBOARD] Screen initialized');
    _loadData();
  }

  Future<void> _loadData() async {
    debugPrint('🔄 [DASHBOARD] Loading data...');

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final productProvider =
          Provider.of<ProductProvider>(context, listen: false);
      final transactionProvider =
          Provider.of<TransactionProvider>(context, listen: false);

      setState(() {
        _currentUser = authProvider.currentUser;
      });

      debugPrint(
          '👤 [DASHBOARD] Current user: ${_currentUser?.name} (Role: ${_currentUser?.role})');

      // Load all required data
      await Future.wait([
        productProvider.loadProducts(),
        productProvider.loadCategories(),
        transactionProvider.loadTransactions(),
      ]);

      debugPrint('✅ [DASHBOARD] All data loaded successfully');
      debugPrint('  - Products: ${productProvider.products.length}');
      debugPrint('  - Categories: ${productProvider.categories.length}');
      debugPrint(
          '  - Transactions: ${transactionProvider.transactions.length}');

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ [DASHBOARD] Error loading data: $e');
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.isAdmin;
    final menuItems = _buildMenuItems(isAdmin);
    final selectedIndex = _selectedIndex.clamp(0, menuItems.length - 1);
    final selectedItem = menuItems[selectedIndex];
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Memuat data...'),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $_errorMessage'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadData,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(selectedItem.label),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Chip(
              avatar: CircleAvatar(
                backgroundColor: AppColors.emerald,
                radius: 14,
                child: Text(
                  _currentUser?.name.substring(0, 1).toUpperCase() ?? 'U',
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
              ),
              label: Text(_currentUser?.name ?? 'User'),
              backgroundColor: AppColors.softGrey,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              debugPrint('🚪 [DASHBOARD] User logging out...');
              authProvider.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      drawer: isWide
          ? null
          : Drawer(
              child: SafeArea(
                child: _DashboardMenuList(
                  user: _currentUser,
                  items: menuItems,
                  selectedIndex: selectedIndex,
                  onSelected: (index) {
                    Navigator.pop(context);
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                ),
              ),
            ),
      body: Row(
        children: [
          if (isWide)
            _DashboardMenuRail(
              user: _currentUser,
              items: menuItems,
              selectedIndex: selectedIndex,
              onSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
            ),
          Expanded(
            child: selectedItem.screen,
          ),
        ],
      ),
    );
  }

  List<_DashboardMenuItem> _buildMenuItems(bool isAdmin) {
    final List<_DashboardMenuItem> items = [];

    // Menu untuk semua user
    items.addAll([
      const _DashboardMenuItem(
        icon: Icons.point_of_sale,
        label: 'POS',
        screen: POSScreen(),
      ),
      const _DashboardMenuItem(
        icon: Icons.inventory_2,
        label: 'Produk',
        screen: ProductScreen(),
      ),
    ]);

    // Menu khusus admin
    if (isAdmin) {
      items.addAll([
        const _DashboardMenuItem(
          icon: Icons.category,
          label: 'Kategori',
          screen: CategoryScreen(),
        ),
        const _DashboardMenuItem(
          icon: Icons.table_restaurant,
          label: 'Meja',
          screen: TableScreen(),
        ),
      ]);
    }

    // Riwayat untuk semua user
    items.add(const _DashboardMenuItem(
      icon: Icons.receipt_long,
      label: 'Riwayat',
      screen: TransactionScreen(),
    ));

    // Menu khusus admin
    if (isAdmin) {
      items.addAll([
        const _DashboardMenuItem(
          icon: Icons.analytics,
          label: 'Analytics',
          screen: AnalyticsScreen(),
        ),
        const _DashboardMenuItem(
          icon: Icons.settings,
          label: 'Pengaturan',
          screen: SettingsScreen(),
        ),
      ]);
    }

    // About untuk semua user
    items.add(const _DashboardMenuItem(
      icon: Icons.info,
      label: 'About',
      screen: AboutScreen(),
    ));

    debugPrint(
        '📋 [DASHBOARD] Built ${items.length} menu items (isAdmin: $isAdmin)');
    return items;
  }
}

class _DashboardMenuItem {
  final IconData icon;
  final String label;
  final Widget screen;

  const _DashboardMenuItem({
    required this.icon,
    required this.label,
    required this.screen,
  });
}

class _DashboardMenuRail extends StatelessWidget {
  final User? user;
  final List<_DashboardMenuItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _DashboardMenuRail({
    required this.user,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        border: Border(
          right: BorderSide(
            color: isDark ? Colors.white10 : AppColors.softGrey,
          ),
        ),
      ),
      child: SafeArea(
        child: _DashboardMenuList(
          user: user,
          items: items,
          selectedIndex: selectedIndex,
          onSelected: onSelected,
          showHeader: true,
        ),
      ),
    );
  }
}

class _DashboardMenuList extends StatelessWidget {
  final User? user;
  final List<_DashboardMenuItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool showHeader;

  const _DashboardMenuList({
    required this.user,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.showHeader = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        if (showHeader)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.emerald,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    (user?.name.isNotEmpty ?? false)
                        ? user!.name.substring(0, 1).toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'User',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (user?.role ?? 'kasir').toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.emeraldDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final item = items[index];
              final selected = index == selectedIndex;

              return Material(
                color: selected ? AppColors.emerald.withOpacity(0.12) : null,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onSelected(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          item.icon,
                          color: selected
                              ? AppColors.emeraldDark
                              : theme.iconTheme.color,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight:
                                  selected ? FontWeight.w800 : FontWeight.w600,
                              color: selected ? AppColors.emeraldDark : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
