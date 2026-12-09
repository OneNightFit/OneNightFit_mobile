import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/catalog/models/product_model.dart';
import 'package:onenightfit_mobile/features/catalog/screens/catalog_screen.dart';
import 'package:onenightfit_mobile/features/catalog/screens/product_form.dart';
import 'package:onenightfit_mobile/features/catalog/services/catalog_services.dart';
import 'package:onenightfit_mobile/features/catalog/widgets/catalog_notification.dart';
import 'package:onenightfit_mobile/features/cart/services/cart_service.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final List<String> _sizes = ['S', 'M', 'L', 'XL'];
  final CatalogService _catalogService = CatalogService();
  final CartService _cartService = CartService();
  late Product _product;
  String _selectedSize = 'M';
  bool _isAddingToCart = false;
  bool _isSavingProduct = false;
  bool _isDeletingProduct = false;
  bool _isWishlisted = false;
  bool _isUpdatingWishlist = false;

  static const Color _bgColor = AppColors.primary900;
  static const Color _unselectedSizeBg = AppColors.primary700;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    _isWishlisted = widget.product.isWishlisted;
    if (_sizes.contains(_product.size)) _selectedSize = _product.size;
  }

  Future<void> _toggleWishlist() async {
    if (!AuthService.isLoggedIn) {
      _showMessage('Silakan login untuk menyimpan produk ke wishlist.');
      return;
    }
    if (!AuthService.isBuyer || _isUpdatingWishlist) return;

    setState(() => _isUpdatingWishlist = true);
    try {
      final isWishlisted = await _catalogService.toggleWishlist(
        _product.id,
        currentlyWishlisted: _isWishlisted,
      );
      if (!mounted) return;
      setState(() => _isWishlisted = isWishlisted);
      _showMessage(
        isWishlisted
            ? 'Produk ditambahkan ke wishlist.'
            : 'Produk dihapus dari wishlist.',
      );
    } catch (error) {
      if (mounted) _showMessage('Wishlist gagal diperbarui: $error');
    } finally {
      if (mounted) setState(() => _isUpdatingWishlist = false);
    }
  }

  Future<void> _handleAddToCart() async {
    if (_isAddingToCart) return;
    setState(() => _isAddingToCart = true);
    try {
      await _cartService.addItem(_product.id, size: _selectedSize);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.primary800,
          title: const Text(
            'Added to cart',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            '${_product.name} (Size $_selectedSize) has been added to your cart.',
            style: const TextStyle(color: Colors.white70, fontFamily: 'InstrumentSerif'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const CatalogScreen()),
        (route) => false,
      );
    } on CartException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _isAddingToCart = false);
    }
  }

  Future<void> _editProduct() async {
    if (_isSavingProduct || _isDeletingProduct) return;

    final formResult = await Navigator.of(context).push<ProductFormResult>(
      MaterialPageRoute<ProductFormResult>(
        builder: (context) => ProductFormPage(initialProduct: _product),
      ),
    );
    if (formResult == null || !mounted) return;

    setState(() => _isSavingProduct = true);
    try {
      final savedProduct = await _catalogService.editProduct(
        formResult.product,
        image: formResult.image,
      );
      if (!mounted) return;
      setState(() => _product = savedProduct);
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _showMessage('Could not update product. $error');
    } finally {
      if (mounted) setState(() => _isSavingProduct = false);
    }
  }

  Future<void> _deleteProduct() async {
    if (_isSavingProduct || _isDeletingProduct) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('“${_product.name}” will be removed from your catalog.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete product'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeletingProduct = true);
    try {
      await _catalogService.deleteProduct(_product.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _showMessage('Could not delete product. $error');
    } finally {
      if (mounted) setState(() => _isDeletingProduct = false);
    }
  }

  void _showMessage(String message) {
    showCatalogNotification(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'OneNightFit',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image / Placeholder Area
            _buildProductImage(context),

            // Product Details Content
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category
                  Text(
                    _product.category.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFE4A4EB),
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.05,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Product Name
                  Text(
                    _product.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'InstrumentSerif',
                      fontSize: 36,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Price
                  Text(
                    _formatPrice(_product.price),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  Text(
                    _product.description,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Sizing Label
                  const Text(
                    'SIZING',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.7,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Size Selector Boxes
                  Row(
                    children: _sizes.map((size) {
                      final bool isSelected = _selectedSize == size;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedSize = size),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 36,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _unselectedSizeBg
                                  : const Color(0xFF321B38),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text(
                              size,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFFE7DEE9),
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),

                  // Rating & reviews
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RATING & REVIEWS',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.7,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFF1C97A),
                            size: 17,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${_product.rating} (${_product.reviewCount} reviews)',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (AuthService.isBuyer)
                    SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _isUpdatingWishlist
                                ? null
                                : _toggleWishlist,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFE7DEE9)),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            icon: _isUpdatingWishlist
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    _isWishlisted
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                  ),
                            label: Text(
                              _isWishlisted
                                  ? 'Remove from wishlist'
                                  : 'Add to wishlist',
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildAddToCartButton(),
                        ],
                      ),
                    ),
                  if (AuthService.isSeller)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isSavingProduct || _isDeletingProduct
                                ? null
                                : _editProduct,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFE7DEE9)),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit product'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isSavingProduct || _isDeletingProduct
                                ? null
                                : _deleteProduct,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            icon: _isDeletingProduct
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.delete_outline_rounded),
                            label: const Text('Delete product'),
                          ),
                        ),
                      ],
                    ),
                  if (_isSavingProduct) ...[
                    const SizedBox(height: 14),
                    const Center(child: CircularProgressIndicator()),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context) {
    final double imageHeight = MediaQuery.of(context).size.height * 0.45;

    if (_product.imageUrl.isNotEmpty) {
      return SizedBox(
        width: double.infinity,
        height: imageHeight,
        child: Image.network(
          _product.imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _checkerboardPlaceholder(imageHeight),
        ),
      );
    }

    return _checkerboardPlaceholder(imageHeight);
  }

  Widget _checkerboardPlaceholder(double height) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(painter: _CheckerboardPainter()),
    );
  }

  Widget _buildAddToCartButton() {
    return ElevatedButton(
      onPressed: _isAddingToCart ? null : _handleAddToCart,
      style: ElevatedButton.styleFrom(
        backgroundColor: _unselectedSizeBg, // Warna tombol Add to Cart
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      ),
      child: _isAddingToCart
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text(
              'Add to cart',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
    );
  }

  String _formatPrice(double price) {
    final digits = price.toStringAsFixed(0);
    final grouped = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'Rp$grouped';
  }
}

class _CheckerboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double cellSize = 18.0;
    final Paint lightPaint = Paint()..color = const Color(0xFFFFFFFF);
    final Paint greyPaint = Paint()..color = const Color(0xFFEDEDED);

    final int cols = (size.width / cellSize).ceil();
    final int rows = (size.height / cellSize).ceil();

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final bool isEven = (row + col) % 2 == 0;
        canvas.drawRect(
          Rect.fromLTWH(col * cellSize, row * cellSize, cellSize, cellSize),
          isEven ? lightPaint : greyPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
