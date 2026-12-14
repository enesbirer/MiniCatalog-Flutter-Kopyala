import 'package:flutter/material.dart';

import '../models/product.dart';

/// Sepetteki tek bir ürün kalemini ve adedini temsil eder.
class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  /// Ürün birim fiyatı ile adedin çarpımını döndürür.
  double get subtotal => product.numericPrice * quantity;
}

/// Uygulama içi sepet durumunu [ChangeNotifier] ile yönetir.
class CartState extends ChangeNotifier {
  final List<CartItem> _items = [];

  /// Sepetteki ürünlerin değiştirilemez listesi.
  List<CartItem> get items => List.unmodifiable(_items);

  /// Sepetteki toplam ürün adedini döndürür.
  int get totalItemCount =>
      _items.fold(0, (total, item) => total + item.quantity);

  /// Sepetteki tüm ürünlerin toplam tutarını hesaplar.
  double get totalAmount =>
      _items.fold(0.0, (total, item) => total + item.subtotal);

  /// Ürünü sepete ekler; zaten varsa adedini 1 artırır.
  void addToCart(Product product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  /// Belirtilen ürünün sepetteki adedini 1 artırır.
  void increaseQuantity(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  /// Belirtilen ürünün sepetteki adedini 1 azaltır; 1'in altına düşerse kaldırır.
  void decreaseQuantity(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  /// Belirtilen ürünü sepetten tamamen kaldırır.
  void removeFromCart(int productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  /// Sepeti tamamen temizler.
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  /// Sayısal tutarı "$1,299" biçiminde metne dönüştürür.
  static String formatPrice(double amount) {
    final isWhole = amount == amount.roundToDouble();
    final fixed = isWhole ? amount.round().toString() : amount.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();

    for (var i = 0; i < intPart.length; i++) {
      final reverseIndex = intPart.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
    }

    if (parts.length > 1) {
      buffer.write('.${parts[1]}');
    }
    return '\$$buffer';
  }
}
