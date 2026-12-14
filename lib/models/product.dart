/// Katalogdaki bir ürünü temsil eden veri modeli.
class Product {
  final int id;
  final String name;
  final String tagline;
  final String description;
  final String price;
  final String currency;
  final String image;
  final Map<String, String> specs;
  final String category;
  final bool preferLocalImage;

  const Product({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.price,
    required this.currency,
    required this.image,
    required this.specs,
    required this.category,
    this.preferLocalImage = false,
  });

  /// Yerel asset görsel tercihini güncelleyerek kopya oluşturur.
  Product copyWith({bool? preferLocalImage}) {
    return Product(
      id: id,
      name: name,
      tagline: tagline,
      description: description,
      price: price,
      currency: currency,
      image: image,
      specs: specs,
      category: category,
      preferLocalImage: preferLocalImage ?? this.preferLocalImage,
    );
  }

  /// JSON verisinden [Product] nesnesi oluşturur.
  factory Product.fromJson(Map<String, dynamic> json) {
    final rawSpecs = json['specs'];
    final parsedSpecs = <String, String>{};
    if (rawSpecs is Map) {
      rawSpecs.forEach((key, value) {
        parsedSpecs[key.toString()] = value.toString();
      });
    }

    final productName = (json['name'] ?? '').toString();
    final rawCategory = json['category']?.toString().trim();

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: productName,
      tagline: (json['tagline'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: (json['price'] ?? '\$0').toString(),
      currency: (json['currency'] ?? 'USD').toString(),
      image: (json['image'] ?? '').toString(),
      specs: parsedSpecs,
      category: (rawCategory != null && rawCategory.isNotEmpty)
          ? rawCategory
          : inferCategory(productName),
    );
  }

  /// [Product] nesnesini JSON haritasına dönüştürür.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'tagline': tagline,
      'description': description,
      'price': price,
      'currency': currency,
      'image': image,
      'specs': specs,
      'category': category,
    };
  }

  /// "$2,499" gibi metin fiyatını hesaplama için sayısal değere çevirir.
  double get numericPrice {
    final cleaned = price.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  /// Ürün görselinin `assets/images/` altındaki yerel yedek dosya yolunu döndürür.
  String get localImageAsset {
    if (image.isEmpty) return '';
    if (image.startsWith('assets/')) return image;
    final uri = Uri.tryParse(image);
    final fileName =
        (uri != null && uri.pathSegments.isNotEmpty) ? uri.pathSegments.last : '';
    if (fileName.isEmpty) return '';
    return 'assets/images/$fileName';
  }

  /// Ürün adına göre basit kategori belirler.
  static String inferCategory(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('iphone')) return 'Telefon';
    if (lower.contains('macbook') || lower.contains('imac')) {
      return 'Bilgisayar';
    }
    if (lower.contains('ipad')) return 'Tablet';
    if (lower.contains('watch')) return 'Saat';
    return 'Ses & Diğer';
  }
}
