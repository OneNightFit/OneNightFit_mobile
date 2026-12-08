import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/catalog/screens/product_detail_screen.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/inspo/models/onf_product_model.dart';

class TaggedProductTile extends StatelessWidget {
  const TaggedProductTile({super.key, required this.product});

  final OnfProduct product;

  void _openDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          category: product.category,
          productName: product.name,
          price: product.price,
          description: product.description,
          rating: product.rating,
          reviewCount: product.reviewCount,
          imageUrl: product.imageUrl.isEmpty ? null : product.imageUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 72,
      height: 72,
      color: AppColors.purple7,
      child: const Icon(Icons.checkroom),
    );

    return Material(
      color: AppColors.purple8,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.purple3),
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
                    : Image.network(
                        product.imageUrl,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => placeholder,
                      ),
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
                          color: AppColors.orange1,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      product.price,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.orange3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.purple2),
            ],
          ),
        ),
      ),
    );
  }
}
