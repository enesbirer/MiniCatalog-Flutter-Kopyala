import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../state/cart_state.dart';
import '../widgets/product_card.dart';

/// Katalog ürünlerinin listelendiği, arama ve kategori filtrelemesinin yapıldığı ana ekran.
class HomeScreen extends StatefulWidget {
  final CartState cartState;
  final ProductService? productService;

  const HomeScreen({
    super.key,
    required this.cartState,
    this.productService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _categories = [
    'Tümü',
    'Telefon',
    'Bilgisayar',
    'Tablet',
    'Saat',
    'Ses & Diğer',
  ];

  late final ProductService _productService;
  final TextEditingController _searchController = TextEditingController();

  List<Product> _allProducts = [];
  bool _isLoading = true;
  bool _isLocalFallback = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedCategory = 'Tümü';

  @override
  void initState() {
    super.initState();
    _productService = widget.productService ?? ProductService();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _productService.fetchProducts();
      if (!mounted) return;
      setState(() {
        _allProducts = result.products;
        _isLocalFallback = result.isFromLocalFallback;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Ürünler yüklenirken bir sorun oluştu.';
        _isLoading = false;
      });
    }
  }

  List<Product> get _filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    return _allProducts.where((product) {
      final matchesCategory = _selectedCategory == 'Tümü' ||
          product.category == _selectedCategory;
      final matchesSearch = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.tagline.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadProducts,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              _buildSearchField(),
              const SizedBox(height: 14),
              _buildBanner(),
              const SizedBox(height: 14),
              _buildCategoryChips(),
              if (_isLocalFallback) ...[
                const SizedBox(height: 10),
                _buildOfflineBanner(),
              ],
              const SizedBox(height: 16),
              _buildProductContent(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mini Katalog',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1C1C1E),
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Hayalindeki cihazı keşfet.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF8E8E93),
                ),
              ),
            ],
          ),
        ),
        ListenableBuilder(
          listenable: widget.cartState,
          builder: (context, _) {
            final count = widget.cartState.totalItemCount;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/cart');
                  },
                  tooltip: 'Sepet',
                  icon: const Icon(
                    Icons.shopping_bag_outlined,
                    size: 26,
                    color: Color(0xFF1C1C1E),
                  ),
                ),
                if (count > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C1C1E),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        '$count',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Ürün ara...',
        hintStyle: const TextStyle(color: Color(0xFF8E8E93), fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: Color(0xFF8E8E93)),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close, size: 18),
              )
            : null,
        filled: true,
        fillColor: const Color(0xFFF5F5F7),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 115,
        width: double.infinity,
        child: Container(
          color: const Color(0xFFF5F5F7),
          child: _isLocalFallback
              ? Image.asset(
                  ProductService.localBannerAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildBannerPlaceholder(),
                )
              : Image.network(
                  ProductService.bannerUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Image.asset(
                      ProductService.localBannerAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildBannerPlaceholder(),
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildBannerPlaceholder() {
    return Container(
      color: const Color(0xFFF5F5F7),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const Row(
        children: [
          Icon(Icons.storefront_outlined, size: 32, color: Color(0xFF1C1C1E)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Haftanın Fırsatları',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1C1C1E),
                  ),
                ),
                Text(
                  'Seçili teknoloji ürünlerini hemen incele.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8E8E93),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            onSelected: (_) {
              setState(() {
                _selectedCategory = category;
              });
            },
            selectedColor: const Color(0xFF1C1C1E),
            backgroundColor: const Color(0xFFF5F5F7),
            showCheckmark: false,
            side: BorderSide.none,
            labelStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : const Color(0xFF1C1C1E),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E5EA)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: Color(0xFF6E6E73)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'API bağlantısı kurulamadı. Yerel ürün listesi gösteriliyor.',
              style: TextStyle(fontSize: 12, color: Color(0xFF6E6E73)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductContent(BuildContext context) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Text(
              _errorMessage!,
              style: const TextStyle(color: Color(0xFF8E8E93)),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _loadProducts,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    final products = _filteredProducts;
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Icon(Icons.search_off, size: 48, color: Color(0xFFC7C7CC)),
            SizedBox(height: 10),
            Text(
              'Aramanıza uygun ürün bulunamadı.',
              style: TextStyle(fontSize: 15, color: Color(0xFF8E8E93)),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          onTap: () {
            Navigator.pushNamed(
              context,
              '/detail',
              arguments: product,
            );
          },
        );
      },
    );
  }
}
