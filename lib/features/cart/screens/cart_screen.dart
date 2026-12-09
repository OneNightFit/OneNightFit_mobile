import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/cart/models/cart_model.dart';
import 'package:onenightfit_mobile/features/cart/services/cart_service.dart';
import 'package:onenightfit_mobile/features/cart/widgets/cart_widgets.dart';
import 'package:onenightfit_mobile/features/catalog/screens/catalog_screen.dart';
import 'package:onenightfit_mobile/features/catalog/screens/product_detail_screen.dart';
import 'package:onenightfit_mobile/features/catalog/services/catalog_services.dart';
import 'package:onenightfit_mobile/features/cart/screens/checkout_screen.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/widgets/bottom_navbar.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService _service = CartService();
  final CatalogService _catalogService = CatalogService();

  CartSummary? _cart;
  bool _loading = true;
  bool _busy = false;
  String? _error;
  // Nullable declarations keep hot reload safe when an older State instance
  // was created before these fields were added.
  Set<String>? _busyItemIds = {};
  Set<String>? _busyStoreSlugs = {};
  bool? _busyAll = false;

  Set<String> get _itemBusyIds => _busyItemIds ??= <String>{};
  Set<String> get _storeBusySlugs => _busyStoreSlugs ??= <String>{};
  bool get _allBusy => _busyAll ?? false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cart = await _service.fetchCart();
      if (!mounted) return;
      setState(() => _cart = cart);
    } on CartException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Something went wrong: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Menjalankan satu operasi API. Rekomendasi dipertahankan untuk aksi yang
  /// tidak mengubah isi keranjang, karena respons API dapat mengacak ulang
  /// rekomendasi pada setiap request.
  Future<void> _run(
    Future<CartSummary> Function() action, {
    bool preserveRecommendations = false,
    String? busyItemId,
    String? busyStoreSlug,
    bool busyAll = false,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      if (busyItemId != null) _itemBusyIds.add(busyItemId);
      if (busyStoreSlug != null) _storeBusySlugs.add(busyStoreSlug);
      _busyAll = busyAll;
    });
    try {
      final cart = await action();
      if (!mounted) return;
      setState(() {
        _cart = preserveRecommendations && _cart != null
            ? _withRecommendations(cart, _cart!.recommendations)
            : cart;
      });
    } on CartException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
      _load();
    } catch (_) {
      if (!mounted) return;
      _showMessage('Something went wrong. Please try again.');
      _load();
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          if (busyItemId != null) _itemBusyIds.remove(busyItemId);
          if (busyStoreSlug != null) _storeBusySlugs.remove(busyStoreSlug);
          _busyAll = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _changeDays(CartItem item, int days) {
    _run(
      () => _service.updateItem(item.id, days: days),
      preserveRecommendations: true,
      busyItemId: item.id,
    );
  }

  void _toggleItem(CartItem item, bool selected) {
    _run(
      () => _service.updateItem(item.id, selected: selected),
      preserveRecommendations: true,
      busyItemId: item.id,
    );
  }

  void _removeItem(CartItem item) {
    _run(
      () => _service.removeItem(item.id),
      preserveRecommendations: true,
      busyItemId: item.id,
    );
  }

  void _toggleStore(CartStore store, bool selected) {
    _run(
      () => _service.selectStore(store.slug, selected: selected),
      preserveRecommendations: true,
      busyStoreSlug: store.slug,
    );
  }

  /// Select All dikerjakan di Flutter: memanggil select-store untuk setiap toko
  /// yang punya item tersedia, lalu memakai ringkasan terakhir dari server.
  void _toggleAll(bool selected) {
    final cart = _cart;
    if (cart == null) return;
    _run(
      () async {
        CartSummary latest = cart;
        for (final store in cart.stores) {
          if (!store.hasAvailableItem) continue;
          latest = await _service.selectStore(store.slug, selected: selected);
        }
        return latest;
      },
      preserveRecommendations: true,
      busyAll: true,
    );
  }

  CartSummary _withRecommendations(
    CartSummary cart,
    List<CartRecommendation> recommendations,
  ) {
    return CartSummary(
      stores: cart.stores,
      total: cart.total,
      totalDisplay: cart.totalDisplay,
      selectedCount: cart.selectedCount,
      itemCount: cart.itemCount,
      canCheckout: cart.canCheckout,
      recommendations: recommendations,
    );
  }

  Future<void> _checkout() async {
    final placed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (context) => const CheckoutScreen()),
    );
    if (placed == true) {
      await _load();
    }
  }

  Future<void> _openRecommendation(CartRecommendation recommendation) async {
    try {
      final product = await _catalogService.fetchProduct(recommendation.id);
      if (!mounted) return;
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (context) => ProductDetailScreen(product: product),
        ),
      );
    } catch (error) {
      if (mounted) {
        _showMessage('Could not load the product details. $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthService.isLoggedIn || !AuthService.isBuyer) {
      return Scaffold(
        backgroundColor: CartColors.background,
        appBar: AppBar(
          backgroundColor: CartColors.header,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text('Your Cart', style: TextStyle(color: Colors.white)),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Please log in as a buyer to access your cart.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
        bottomNavigationBar: const BottomNavbar(
          currentDestination: BottomNavDestination.cart,
        ),
      );
    }

    final cart = _cart;
    return Scaffold(
      backgroundColor: CartColors.background,
      appBar: AppBar(
        backgroundColor: CartColors.header,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to catalog',
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const CatalogScreen()),
          ),
        ),
        title: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.primary100, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(bounds),
          child: const Text(
            'Your Cart',
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'InstrumentSerif',
              fontSize: 26,
              fontWeight: FontWeight.w400,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
      body: _buildBody(cart),
      bottomNavigationBar: cart == null || cart.isEmpty
          ? const BottomNavbar(currentDestination: BottomNavDestination.cart)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildSummaryBar(cart),
                const BottomNavbar(
                  currentDestination: BottomNavDestination.cart,
                ),
              ],
            ),
    );
  }

  Widget _buildBody(CartSummary? cart) {
    if (_loading && cart == null) {
      return const Center(
        child: CircularProgressIndicator(color: CartColors.accentEnd),
      );
    }
    if (_error != null && cart == null) {
      return _ErrorState(message: _error!, onRetry: _load);
    }

    final recommendations =
        cart?.recommendations ?? const <CartRecommendation>[];

    if (cart == null || cart.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            const SizedBox(height: 120),
            const Center(
              child: Text(
                'There are no items in your cart yet.',
                textAlign: TextAlign.center,
                style: TextStyle(color: CartColors.muted),
              ),
            ),
            CartRecommendationSection(
              items: recommendations,
              onProductTap: _openRecommendation,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          for (final store in cart.stores) ..._storeWidgets(store),
          CartRecommendationSection(
            items: recommendations,
            onProductTap: _openRecommendation,
          ),
        ],
      ),
    );
  }

  List<Widget> _storeWidgets(CartStore store) {
    return [
      for (final item in store.items)
        CartItemTile(
          key: ValueKey(item.id),
          store: store,
          storeEnabled:
              store.hasAvailableItem &&
              !_storeBusySlugs.contains(store.slug) &&
              !_allBusy,
          onStoreChanged: (selected) => _toggleStore(store, selected),
          item: item,
          busy:
              _itemBusyIds.contains(item.id) ||
              _storeBusySlugs.contains(store.slug) ||
              _allBusy,
          onSelectedChanged: (selected) => _toggleItem(item, selected),
          onDaysChanged: (days) => _changeDays(item, days),
          onRemove: () => _removeItem(item),
        ),
    ];
  }

  Widget _buildSummaryBar(CartSummary cart) {
    final selectable = cart.stores
        .expand((store) => store.items)
        .where((item) => item.available)
        .length;
    final allSelected = selectable > 0 && cart.selectedCount == selectable;
    final someSelected = cart.selectedCount > 0 && !allSelected;

    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: const BoxDecoration(color: CartColors.header),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  cart.totalDisplay,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Checkbox(
                  value: allSelected ? true : (someSelected ? null : false),
                  tristate: true,
                  side: const BorderSide(color: Colors.white70, width: 1.5),
                  activeColor: CartColors.accentEnd,
                  checkColor: Colors.white,
                  onChanged: selectable > 0 && !_busy
                      ? (_) => _toggleAll(!allSelected)
                      : null,
                ),
                const Text('Select All', style: TextStyle(color: Colors.white)),
                const Spacer(),
                CartGradientButton(
                  label: 'Checkout',
                  onPressed: cart.canCheckout && !_busy ? _checkout : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            CartGradientButton(label: 'Try again', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
