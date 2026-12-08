import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/catalog/models/product_model.dart';
import 'package:onenightfit_mobile/features/catalog/widgets/product_card.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onProductTap, // Tambahkan callback onProductTap
    this.showFavoriteToggle = true,
  });

  final List<Product> products;
  final bool Function(Product product) isFavorite;
  final void Function(Product product) onFavoriteTap;
  final ValueChanged<Product> onProductTap; // Tambahkan callback onProductTap
  final bool showFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 112),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 13,
          mainAxisSpacing: 14,
          mainAxisExtent: 310, // Sesuaikan ukuran card
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final product = products[index];
          // === Teruskan callback onTap ke ProductCard ===
          return ProductCard(
            product: product,
            isFavorite: isFavorite(product),
            onFavoriteTap: () => onFavoriteTap(product),
            onTap: onProductTap, // Teruskan callback onProductTap
            showFavoriteToggle: showFavoriteToggle,
          );
        }, childCount: products.length),
      ),
    );
  }
}
