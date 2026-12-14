import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;

import '../models/product.dart';

/// Ürün yükleme sonucunu ve verinin yerel yedekten gelip gelmediğini tutar.
class ProductLoadResult {
  final List<Product> products;
  final bool isFromLocalFallback;

  const ProductLoadResult({
    required this.products,
    required this.isFromLocalFallback,
  });
}

/// Ürün verilerini WantAPI üzerinden veya çevrimdışı yerel JSON'dan yükler.
class ProductService {
  static const String apiUrl = 'https://wantapi.com/products.php';
  static const String bannerUrl = 'https://wantapi.com/assets/banner.png';
  static const String localJsonAsset = 'assets/data/products.json';
  static const String localBannerAsset = 'assets/images/banner.png';

  /// Önce uzak API'den ürünleri çekmeyi dener; bağlantı başarısız olursa
  /// yerel `assets/data/products.json` dosyasını kullanır.
  Future<ProductLoadResult> fetchProducts() async {
    try {
      final jsonString = await _fetchRemoteJson(apiUrl);
      final products = parseProductsJson(jsonString);
      if (products.isNotEmpty) {
        return ProductLoadResult(
          products: products,
          isFromLocalFallback: false,
        );
      }
    } catch (_) {
      // Ağ hatası veya API erişilemediğinde yerel yedek JSON'a geçilir.
    }

    final localProducts = await loadLocalProducts();
    return ProductLoadResult(
      products: localProducts,
      isFromLocalFallback: true,
    );
  }

  /// Yerel `assets/data/products.json` dosyasından ürünleri okur.
  Future<List<Product>> loadLocalProducts() async {
    final jsonString = await rootBundle.loadString(localJsonAsset);
    return parseProductsJson(jsonString)
        .map((product) => product.copyWith(preferLocalImage: true))
        .toList();
  }

  /// Dart'ın yerleşik `HttpClient` sınıfı ile ek paket kullanmadan GET isteği atar.
  Future<String> _fetchRemoteJson(String url) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 6);
    try {
      final request = await client
          .getUrl(Uri.parse(url))
          .timeout(const Duration(seconds: 6));
      final response = await request
          .close()
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      return await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 8));
    } finally {
      client.close();
    }
  }

  /// Ham JSON metnini [Product] listesine dönüştürür.
  static List<Product> parseProductsJson(String jsonString) {
    final decoded = jsonDecode(jsonString);
    final List<dynamic> rawList;

    if (decoded is Map<String, dynamic> && decoded['data'] is List) {
      rawList = decoded['data'] as List<dynamic>;
    } else if (decoded is List<dynamic>) {
      rawList = decoded;
    } else {
      return [];
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }
}
