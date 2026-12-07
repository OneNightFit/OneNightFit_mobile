import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/catalog/models/product_model.dart';
import 'package:onenightfit_mobile/catalog/screens/product_detail_screen.dart';
import 'package:onenightfit_mobile/catalog/screens/product_form.dart';
import 'package:onenightfit_mobile/catalog/widgets/product_grid.dart';
import 'package:onenightfit_mobile/widgets/left_drawer.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final List<Product> _products = List<Product>.of(sampleProducts);
  final Set<String> _favoriteIds = <String>{};
  String _selectedCategory = 'All';

  List<Product> get _visibleProducts {
    if (_selectedCategory == 'All') return _products;
    return _products
        .where((product) => product.category == _selectedCategory)
        .toList();
  }

  Future<void> _addProduct() async {
    final product = await Navigator.of(context).push<Product>(
      MaterialPageRoute(builder: (context) => const ProductFormPage()),
    );
    if (product != null && mounted) {
      setState(() {
        _products.insert(0, product);
        _selectedCategory = 'All';
      });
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
          category: product.category,
          productName: product.name,
          price: _formatPrice(product.price),
          description: product.description,
          rating: product.rating,
          reviewCount: 0,
          imageUrl: product.imageUrl,
        ),
      ),
    );
  }

  String _formatPrice(int price) {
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
      ),
      drawer: const LeftDrawer(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 4),
        child: FloatingActionButton.extended(
          onPressed: _addProduct,
          backgroundColor: const Color(0xFF4A2852),
          foregroundColor: Colors.white,
          elevation: 5,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Add Product',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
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
                          label: Text(category),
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
          if (products.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 100),
                  child: Text(
                    'No pieces in this category yet.',
                    style: TextStyle(color: Color(0xFF807484)),
                  ),
                ),
              ),
            )
          else
            ProductGrid(
              products: products,
              isFavorite: (product) => _favoriteIds.contains(product.id),
              onFavoriteTap: _toggleFavorite,
              onProductTap: _openProduct,
            ),
        ],
      ),
    );
  }
}
