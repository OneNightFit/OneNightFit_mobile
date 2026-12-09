import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/catalog/models/product_model.dart';
import 'package:onenightfit_mobile/features/catalog/screens/product_detail_screen.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/inspo/models/onf_product_model.dart';
import 'package:onenightfit_mobile/widgets/app_network_image.dart';

class TaggedProductTile extends StatelessWidget {
  const TaggedProductTile({super.key, required this.product});

  final OnfProduct product;

  /// Mengubah "150000.00", "Rp 150.000", atau "$29.99" menjadi double.
  double _parsePrice(String text) {
    final raw = RegExp(r'\d[\d.,]*').stringMatch(text) ?? '';
    final decimal = RegExp(r'[.,](\d{1,2})$').firstMatch(raw);
    final whole = (decimal == null ? raw : raw.substring(0, decimal.start))
        .replaceAll(RegExp(r'[.,]'), '');
    return double.tryParse('$whole.${decimal?.group(1) ?? '0'}') ?? 0;
  }

  void _openDetail(BuildContext context) {
    final detail = Product(
      id: product.id,
      name: product.name,
      seller: '', // tidak ada di OnfProduct
      size: '', // tidak ada di OnfProduct
      description: product.description,
      category: categoryLabel(product.category),
      categoryCode: product.category,
      price: _parsePrice(product.price),
      rating: product.rating,
      reviewCount: product.reviewCount,
      imageUrl: product.imageUrl,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(product: detail),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 72,
      height: 72,
      color: AppColors.primary700,
      child: const Icon(Icons.checkroom),
    );

    return Material(
      color: AppColors.primary800,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.primary300),
      ),
      child: InkWell(
        onTap: () => _openDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: product.imageUrl.isEmpty
                    ? placeholder
                    : AppNetworkImage(product.imageUrl, width: 72, height: 72),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    if (product.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        product.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondary100,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      product.price,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary300,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.primary200),
            ],
          ),
        ),
      ),
    );
  }
}