import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/catalog/models/product_model.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onTap,
    this.showFavoriteToggle = true,
  });

  final Product product;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final bool showFavoriteToggle;
  // === Callback untuk navigasi ===
  final ValueChanged<Product> onTap;

  @override
  Widget build(BuildContext context) {
    const cardColor = Color(0xFF28182E);

    // === Bungkus Container utama dengan Material dan InkWell untuk efek klik ===
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => onTap(product), // Panggil callback saat card diklik
        child: Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF49364F), width: 0.8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x170F0714),
                blurRadius: 16,
                offset: Offset(0, 7),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Expanded(
                flex: 7,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        // == Product Image ==
                        child: Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const _ImagePlaceholder();
                          },
                          errorBuilder: (context, error, stackTrace) =>
                              const _ImagePlaceholder(),
                        ),
                      ),
                    ),
                    if (showFavoriteToggle)
                      Positioned(
                        top: 14,
                        right: 14,
                        // === Favorite Button ===
                        child: Material(
                          color: const Color(0xFFDCC8E6),
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: IconButton(
                            onPressed: onFavoriteTap,
                            tooltip: isFavorite
                                ? 'Remove from favorites'
                                : 'Add to favorites',
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 19,
                              color: const Color(0xFF55295C),
                            ),
                            constraints: const BoxConstraints.tightFor(
                              width: 38,
                              height: 38,
                            ),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              product.category.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFB79CBE),
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.05,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatPrice(product.price),
                            style: const TextStyle(
                              color: Color(0xFFF7F1F8),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFFFAFF),
                          fontFamily: 'Georgia',
                          fontSize: 17,
                          height: 1.1,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFF1C97A),
                            size: 17,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            product.rating.toStringAsFixed(1),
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000) return 'Rp${(price / 1000).round()}k';
    return 'Rp$price';
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFF3A2A40),
      child: Center(
        child: Icon(
          Icons.checkroom_outlined,
          color: Color(0xFFB79CBE),
          size: 34,
        ),
      ),
    );
  }
}
