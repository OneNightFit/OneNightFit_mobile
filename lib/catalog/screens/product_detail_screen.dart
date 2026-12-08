import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/cart/services/cart_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final String category;
  final String productId;
  final String productName;
  final String price;
  final String description;
  final double rating;
  final int reviewCount;
  final String? imageUrl;

  const ProductDetailScreen({
    super.key,
    required this.category,
    required this.productId,
    required this.productName,
    required this.price,
    required this.description,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final List<String> _sizes = ['S', 'M', 'L', 'XL'];
  String _selectedSize = 'M';
  final CartService _cartService = CartService();
  bool _isAddingToCart = false;

  static const Color _bgColor = Color(0xFF0D000E);
  static const Color _brandPurple = Color(0xFF4F0156);
  static const Color _unselectedSizeBg = Color(0xFF700070);
  static const Color _textPrimary = Color(0xFFFFFAFF);

  Future<void> _handleAddToCart() async {
    if (_isAddingToCart) return;
    setState(() => _isAddingToCart = true);
    try {
      await _cartService.addItem(widget.productId, size: _selectedSize);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _brandPurple,
          behavior: SnackBarBehavior.floating,
          content: Text(
            '${widget.productName} (Size $_selectedSize) added to cart',
            style: const TextStyle(
              color: _textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    } on CartException catch (error) {
      if (mounted) _showCartMessage(error.message);
    } catch (_) {
      if (mounted) _showCartMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _isAddingToCart = false);
    }
  }

  void _showCartMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
                    widget.category.toUpperCase(),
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
                    widget.productName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Georgia',
                      fontSize: 36,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Price
                  Text(
                    widget.price,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  Text(
                    widget.description,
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

                  // Bottom Row: Rating & Reviews + Add to Cart Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Rating & Reviews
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
                                '${widget.rating} (${widget.reviewCount} reviews)',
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

                      // Add to Cart Button
                      _buildAddToCartButton(),
                    ],
                  ),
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

    if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty) {
      return SizedBox(
        width: double.infinity,
        height: imageHeight,
        child: Image.network(
          widget.imageUrl!,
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
              'Add to Cart',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
    );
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
