import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/catalog/models/product_model.dart';
import 'package:onenightfit_mobile/features/catalog/services/catalog_services.dart';
import 'package:onenightfit_mobile/features/catalog/screens/product_detail_screen.dart';
import 'package:onenightfit_mobile/features/catalog/screens/product_form.dart';
import 'package:onenightfit_mobile/features/catalog/screens/my_wishlist_screen.dart';
import 'package:onenightfit_mobile/features/catalog/widgets/product_grid.dart';
import 'package:onenightfit_mobile/features/catalog/widgets/catalog_notification.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/widgets/bottom_navbar.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final CatalogService _catalogService = CatalogService();
  final TextEditingController _searchController = TextEditingController();
  List<Product> _products = <Product>[];
  final Set<String> _favoriteIds = <String>{};
  final Set<String> _wishlistUpdatingIds = <String>{};
  String _selectedCategory = 'All';
  bool _isLoading = true;
  String? _error;

  static const Color _bgColor = AppColors.primary900;
  static const Color _textPrimary = AppColors.neutral0;
  static const Color _textSecondary = AppColors.neutral300;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  List<Product> get _visibleProducts {
    final query = _searchController.text.trim().toLowerCase();
    final products = AuthService.isSeller
        ? _products.where((product) => product.isOwner)
        : _products;
    return products.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' ||
          product.categoryCode == _selectedCategory;
      final matchesSearch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query) ||
          product.seller.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  Future<void> _toggleFavorite(Product product) async {
    if (!AuthService.isLoggedIn) {
      _showMessage('Login terlebih dahulu untuk menambahkan produk ke wishlist.');
      return;
    }
    if (AuthService.isSeller || _wishlistUpdatingIds.contains(product.id)) {
      return;
    }

    final wasWishlisted = _favoriteIds.contains(product.id);
    setState(() => _wishlistUpdatingIds.add(product.id));
    try {
      final isWishlisted = await _catalogService.toggleWishlist(
        product.id,
        currentlyWishlisted: wasWishlisted,
      );
      if (!mounted) return;
      setState(() {
        if (isWishlisted) {
          _favoriteIds.add(product.id);
        } else {
          _favoriteIds.remove(product.id);
        }
      });
      _showMessage(
        isWishlisted
            ? 'produk ditambahkan ke wishlist'
            : 'produk dihapus dari wishlist',
      );
    } catch (error) {
      if (mounted) _showMessage('wishlist gagal diperbarui: $error');
    } finally {
      if (mounted) setState(() => _wishlistUpdatingIds.remove(product.id));
    }
  }

  void _showMessage(String message) {
    showCatalogNotification(context, message);
  }

  Future<void> _openWishlist() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (context) => const MyWishlistScreen()),
    );
    if (mounted) _loadProducts();
  }

  Future<void> _openProduct(Product product) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => ProductDetailScreen(product: product),
      ),
    );
    if (mounted) _loadProducts();
  }

  Future<void> _addProduct() async {
    final formResult = await Navigator.of(context).push<ProductFormResult>(
      MaterialPageRoute<ProductFormResult>(
        builder: (context) => const ProductFormPage(),
      ),
    );
    if (formResult == null || !mounted) return;

    try {
      final createdProduct = await _catalogService.createProduct(
        formResult.product,
        image: formResult.image,
      );
      if (!mounted) return;
      setState(() => _products = [..._products, createdProduct]);
      _showMessage('Product added successfully.');
    } catch (error) {
      if (mounted) _showMessage('Could not add product. $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = _visibleProducts;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.primary800,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _textPrimary),
        title: const Text(
          'Catalog',
          style: TextStyle(
            color: _textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w500,
            fontFamily: 'InstrumentSerif',
            letterSpacing: 0.2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _openWishlist,
            tooltip: 'My Wishlist',
            icon: const Icon(Icons.star_outline_rounded),
          ),
          IconButton(
            onPressed: _loadProducts,
            tooltip: 'Refresh catalog',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavbar(
        currentDestination: BottomNavDestination.catalog,
      ),
      floatingActionButton: AuthService.isSeller
          ? Container(
              decoration: ShapeDecoration(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                gradient: AppColors.buttonGradient,
              ),
              child: FloatingActionButton.extended(
                onPressed: _addProduct,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Product', style: TextStyle(color: AppColors.neutral0)),
                backgroundColor: Colors.transparent,
                elevation: 0,
                focusElevation: 0,
                hoverElevation: 0,
                highlightElevation: 0,
              ),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 40, 40, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Browse the latest outfits',
                    style: TextStyle(
                      color: AppColors.secondary50,
                      fontFamily: 'InstrumentSerif',
                      fontStyle: FontStyle.italic,
                      fontSize: 36,
                      height: 1.1,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Find your look for the night.',
                    style: TextStyle(
                      color: _textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Manrope',
                    ),
                  ),
                  const SizedBox(height: 17),
                  TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      color: Color(0xFF241A28),
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search outfits...',
                      hintStyle: const TextStyle(color: AppColors.primary800),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primary800,
                      ),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                              color: AppColors.primary900,
                              tooltip: 'Clear search',
                            ),
                      filled: true,
                      fillColor: AppColors.primary50,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFF9B879F)),
                      ),
                    ),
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
                                ? AppColors.primary50
                                : AppColors.primary700,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          backgroundColor: AppColors.primary50,
                          selectedColor: AppColors.primary700,
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary700
                                : AppColors.primary50,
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
              showFavoriteToggle: !AuthService.isSeller,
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
