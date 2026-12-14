import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_katalog/models/product.dart';
import 'package:mini_katalog/screens/cart_screen.dart';
import 'package:mini_katalog/screens/home_screen.dart';
import 'package:mini_katalog/screens/product_detail_screen.dart';
import 'package:mini_katalog/services/product_service.dart';
import 'package:mini_katalog/state/cart_state.dart';

/// Testlerde ağa çıkmadan yerel JSON fallback davranışını simüle eden servis.
class _OfflineProductService extends ProductService {
  @override
  Future<ProductLoadResult> fetchProducts() async {
    final products = await loadLocalProducts();
    return ProductLoadResult(
      products: products,
      isFromLocalFallback: true,
    );
  }
}

void main() {
  test('Product fromJson ve toJson dönüşümleri doğru çalışır', () {
    final sampleJson = {
      'id': 1,
      'name': 'iPhone 15 Pro',
      'tagline': 'Titanium. So strong.',
      'description': 'Açıklama metni',
      'price': '\$999',
      'currency': 'USD',
      'image': 'https://wantapi.com/assets/images/iphone.png',
      'specs': {'chip': 'A17 Pro', 'material': 'Titanium'},
    };

    final product = Product.fromJson(sampleJson);
    expect(product.id, 1);
    expect(product.name, 'iPhone 15 Pro');
    expect(product.numericPrice, 999.0);
    expect(product.category, 'Telefon');
    expect(product.localImageAsset, 'assets/images/iphone.png');

    final serialized = product.toJson();
    expect(serialized['name'], 'iPhone 15 Pro');
    expect(serialized['specs'], {'chip': 'A17 Pro', 'material': 'Titanium'});
  });

  test('CartState ürün ekleme, adet değiştirme ve silme işlemleri doğru çalışır', () {
    final cart = CartState();
    const product = Product(
      id: 20,
      name: 'HomePod Mini',
      tagline: 'Color-pop.',
      description: 'Kompakt akıllı hoparlör.',
      price: '\$99',
      currency: 'USD',
      image: 'assets/images/homepod_mini.png',
      specs: {'size': '3.3 inches'},
      category: 'Ses & Diğer',
    );

    expect(cart.totalItemCount, 0);
    expect(cart.totalAmount, 0.0);

    cart.addToCart(product);
    expect(cart.totalItemCount, 1);
    expect(cart.totalAmount, 99.0);

    cart.increaseQuantity(product.id);
    expect(cart.totalItemCount, 2);
    expect(cart.totalAmount, 198.0);

    cart.decreaseQuantity(product.id);
    expect(cart.totalItemCount, 1);

    cart.removeFromCart(product.id);
    expect(cart.items, isEmpty);
    expect(cart.totalAmount, 0.0);
  });

  testWidgets('Yerel JSON ile ana sayfa, detay, sepet ve boş sepet akışı çalışır',
      (WidgetTester tester) async {
    final cartState = CartState();

    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(
                builder: (_) => HomeScreen(
                  cartState: cartState,
                  productService: _OfflineProductService(),
                ),
              );
            case '/detail':
              final product = settings.arguments as Product;
              return MaterialPageRoute(
                builder: (_) => ProductDetailScreen(
                  product: product,
                  cartState: cartState,
                ),
              );
            case '/cart':
              return MaterialPageRoute(
                builder: (_) => CartScreen(cartState: cartState),
              );
            default:
              return null;
          }
        },
      ),
    );

    // Yerel JSON yüklensin
    await tester.pumpAndSettle();

    expect(find.text('Mini Katalog'), findsOneWidget);
    expect(find.text('iPhone 15 Pro'), findsOneWidget);

    // Kategori filtreleme ve arama testi
    await tester.tap(find.text('Bilgisayar'));
    await tester.pumpAndSettle();
    expect(find.text('MacBook Pro 16"'), findsOneWidget);
    expect(find.text('iPhone 15 Pro'), findsNothing);

    await tester.tap(find.text('Tümü'));
    await tester.pumpAndSettle();

    // Ürün kartına tıkla ve detay ekranına git
    final productFinder = find.text('iPhone 15 Pro');
    await tester.ensureVisible(productFinder);
    await tester.pumpAndSettle();
    await tester.tap(productFinder);
    await tester.pumpAndSettle();

    expect(find.text('Ürün Detayı'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Özellikler'), 100);
    expect(find.text('Özellikler'), findsOneWidget);

    // Sepete ekle
    await tester.tap(find.text('Sepete Ekle'));
    await tester.pumpAndSettle();

    expect(find.text('iPhone 15 Pro sepete eklendi.'), findsOneWidget);

    // Sepet sayfasına git
    await tester.tap(find.text('Sepete Git'));
    await tester.pumpAndSettle();

    expect(find.text('Sepet'), findsOneWidget);
    expect(find.text('Toplam Tutar'), findsOneWidget);

    // Ürünü sepetten kaldır ve boş sepet ekranını doğrula
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Sepetiniz boş'), findsOneWidget);
  });
}
