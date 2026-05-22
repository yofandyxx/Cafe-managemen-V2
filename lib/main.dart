import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scms_pro/core/theme/app_theme.dart';
import 'package:scms_pro/providers/auth_provider.dart';
import 'package:scms_pro/providers/theme_provider.dart';
import 'package:scms_pro/providers/product_provider.dart';
import 'package:scms_pro/providers/cart_provider.dart';
import 'package:scms_pro/providers/transaction_provider.dart';
import 'package:scms_pro/screens/auth/login_screen.dart';
import 'package:scms_pro/screens/splash/splash_screen.dart';

void main() {
  // Enable debug printing
  debugPrint('🚀 SCMS PRO Application Starting...');

  // Optional: Set zone for error handling
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('📱 Building MyApp...');

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          debugPrint('✅ AuthProvider created');
          return AuthProvider();
        }),
        ChangeNotifierProvider(create: (_) {
          debugPrint('✅ ThemeProvider created');
          return ThemeProvider();
        }),
        ChangeNotifierProvider(create: (_) {
          debugPrint('✅ ProductProvider created');
          return ProductProvider();
        }),
        ChangeNotifierProvider(create: (_) {
          debugPrint('✅ CartProvider created');
          return CartProvider();
        }),
        ChangeNotifierProvider(create: (_) {
          debugPrint('✅ TransactionProvider created');
          return TransactionProvider();
        }),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'SCMS PRO',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode:
                themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const SplashScreen(),
            routes: {
              '/login': (context) {
                debugPrint('🔐 Navigating to LoginScreen');
                return const LoginScreen();
              },
              '/splash': (context) {
                debugPrint('✨ Navigating to SplashScreen');
                return const SplashScreen();
              },
            },
          );
        },
      ),
    );
  }
}
