import 'package:flutter/material.dart';

import 'models/product.dart';
import 'screens/cart_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_detail_screen.dart';
import 'state/cart_state.dart';

void main() {
  runApp(const MiniKatalogApp());
}

/// Uygulamanın kök widget'ı ve adlandırılmış rota (Named Routes) yöneticisi.
class MiniKatalogApp extends StatefulWidget {
  const MiniKatalogApp({super.key});

  @override
  State<MiniKatalogApp> createState() => _MiniKatalogAppState();
}

class _MiniKatalogAppState extends State<MiniKatalogApp> {
  final CartState _cartState = CartState();

  @override
  void dispose() {
    _cartState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Katalog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1C1C1E),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (_) => HomeScreen(cartState: _cartState),
            );
          case '/detail':
            final product = settings.arguments as Product;
            return MaterialPageRoute(
              builder: (_) => ProductDetailScreen(
                product: product,
                cartState: _cartState,
              ),
            );
          case '/cart':
            return MaterialPageRoute(
              builder: (_) => CartScreen(cartState: _cartState),
            );
          default:
            return MaterialPageRoute(
              builder: (_) => HomeScreen(cartState: _cartState),
            );
        }
      },
    );
  }
}
