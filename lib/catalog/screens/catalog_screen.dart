import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/catalog/models/product_model.dart';
import 'package:onenightfit_mobile/catalog/services/catalog_services.dart';
import 'package:onenightfit_mobile/catalog/screens/product_detail_screen.dart';
import 'package:onenightfit_mobile/catalog/widgets/product_grid.dart';
import 'package:onenightfit_mobile/widgets/left_drawer.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final CatalogService _catalogService = CatalogService();
  List<Product> _products = <Product>[];
  final Set<String> _favoriteIds = <String>{};
  String _selectedCategory = 'All';
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  List<Product> get _visibleProducts {
    if (_selectedCategory == 'All') return _products;
    return _products
        .where((product) => product.categoryCode == _selectedCategory)
        .toList();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final products = await _catalogService.fetchProducts();
      if (!mounted) return;
      setState(() {
        _products = products;
        _favoriteIds
          ..clear()
          ..addAll(
            products
                .where((product) => product.isWishlisted)
                .map((product) => product.id),
          );
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _toggleFavorite(Product product) {
    setState(() {
      if (!_favoriteIds.add(product.id)) _favoriteIds.remove(product.id);
    });
  }

  void _openProduct(Product product) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ProductDetailScreen(
          productId: product.id,
          category: product.category,
          productName: product.name,
          price: _formatPrice(product.price),
          description: product.description,
          rating: product.rating,
          reviewCount: product.reviewCount,
          imageUrl: product.imageUrl,
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    final digits = price.toString();
    final grouped = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'Rp$grouped';
  }

  @override
  Widget build(BuildContext context) {
    final products = _visibleProducts;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF7FA),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF321B38)),
        title: const Text(
          'OneNightFit',
          style: TextStyle(
            color: Color(0xFF321B38),
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadProducts,
            tooltip: 'Refresh catalog',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 17, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Catalog',
                    style: TextStyle(
                      color: Color(0xFF29162F),
                      fontFamily: 'Georgia',
                      fontSize: 36,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Find your look for the night.',
                    style: TextStyle(color: Color(0xFF807484), fontSize: 14),
                  ),
                  const SizedBox(height: 23),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: productCategories.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 9),
                      itemBuilder: (context, index) {
                        final category = productCategories[index];
                        final isSelected = category == _selectedCategory;
                        return ChoiceChip(
                          label: Text(categoryLabel(category)),
                          selected: isSelected,
                          showCheckmark: false,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF665A6D),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          backgroundColor: Colors.white,
                          selectedColor: const Color(0xFF4A2852),
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFF4A2852)
                                : const Color(0xFFE7DEE9),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Text(
                        'THE EDIT',
                        style: TextStyle(
                          color: Color(0xFF9B879F),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.7,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${products.length} pieces',
                        style: const TextStyle(
                          color: Color(0xFF8B7F8F),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                ],
              ),
            ),
          ),
          if (_isLoading && products.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null && products.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _CatalogMessage(
                message: 'Could not load products.\n$_error',
                actionLabel: 'Try again',
                onAction: _loadProducts,
              ),
            )
          else if (products.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: _CatalogMessage(message: 'No products found.'),
            )
          else ...[
            if (_isLoading)
              const SliverToBoxAdapter(
                child: LinearProgressIndicator(minHeight: 2),
              ),
            if (_error != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Refresh failed: $_error',
                    style: const TextStyle(color: Color(0xFF807484)),
                  ),
                ),
              ),
            ProductGrid(
              products: products,
              isFavorite: (product) => _favoriteIds.contains(product.id),
              onFavoriteTap: _toggleFavorite,
              onProductTap: _openProduct,
            ),
          ],
        ],
      ),
    );
  }
}

class _CatalogMessage extends StatelessWidget {
  const _CatalogMessage({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF807484)),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
