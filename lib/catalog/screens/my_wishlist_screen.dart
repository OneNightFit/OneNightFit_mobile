import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/catalog/models/product_model.dart';
import 'package:onenightfit_mobile/catalog/screens/product_detail_screen.dart';
import 'package:onenightfit_mobile/catalog/services/catalog_services.dart';
import 'package:onenightfit_mobile/catalog/widgets/product_grid.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';

class MyWishlistScreen extends StatefulWidget {
  const MyWishlistScreen({super.key});

  @override
  State<MyWishlistScreen> createState() => _MyWishlistScreenState();
}

class _MyWishlistScreenState extends State<MyWishlistScreen> {
  final CatalogService _catalogService = CatalogService();
  List<Product> _products = <Product>[];
  final Set<String> _updatingIds = <String>{};
  bool _isLoading = true;
  String? _error;

  static const Color _background = Color(0xFF0D000E);
  static const Color _purple = Color(0xFF4F0156);

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    if (!AuthService.isLoggedIn || AuthService.isSeller) {
      setState(() {
        _products = <Product>[];
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final products = await _catalogService.fetchProducts();
      if (!mounted) return;
      setState(() {
        _products = products
            .where((product) => product.isWishlisted)
            .toList(growable: false);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _removeFromWishlist(Product product) async {
    if (!AuthService.isLoggedIn || AuthService.isSeller) return;
    if (_updatingIds.contains(product.id)) return;

    setState(() => _updatingIds.add(product.id));
    try {
      final isWishlisted = await _catalogService.toggleWishlist(
        product.id,
        currentlyWishlisted: true,
      );
      if (!mounted) return;
      if (!isWishlisted) {
        setState(() {
          _products.removeWhere((item) => item.id == product.id);
        });
        _showMessage('produk dihapus dari wishlist');
      }
    } catch (_) {
      if (mounted) _showMessage('wishlist gagal diperbarui');
    } finally {
      if (mounted) setState(() => _updatingIds.remove(product.id));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openProduct(Product product) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ProductDetailScreen(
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

  String get _emptyMessage {
    if (!AuthService.isLoggedIn) {
      return 'Silakan login untuk melihat wishlist Anda.';
    }
    if (AuthService.isSeller) {
      return 'Wishlist hanya tersedia untuk akun pembeli.';
    }
    return 'Wishlist Anda masih kosong.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _purple,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'My Wishlist',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _loadWishlist,
            tooltip: 'Refresh wishlist',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          if (_isLoading && _products.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null && _products.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _WishlistMessage(
                message: 'Wishlist gagal dimuat.\n$_error',
                actionLabel: 'Coba lagi',
                onAction: _loadWishlist,
              ),
            )
          else if (_products.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _WishlistMessage(message: _emptyMessage),
            )
          else ...[
            if (_isLoading)
              const SliverToBoxAdapter(
                child: LinearProgressIndicator(minHeight: 2),
              ),
            ProductGrid(
              products: _products,
              isFavorite: (_) => true,
              onFavoriteTap: _removeFromWishlist,
              onProductTap: _openProduct,
              showFavoriteToggle: !AuthService.isSeller,
            ),
          ],
        ],
      ),
    );
  }
}

class _WishlistMessage extends StatelessWidget {
  const _WishlistMessage({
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
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFB7A6BB)),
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
