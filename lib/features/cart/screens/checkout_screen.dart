import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/cart/models/cart_model.dart';
import 'package:onenightfit_mobile/features/cart/services/cart_service.dart';
import 'package:onenightfit_mobile/features/cart/widgets/cart_widgets.dart';

const Color _selectedFill = Color(0xFF7A1F8C);

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final CartService _service = CartService();

  CheckoutSummary? _checkout;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  /// Pilihan pengiriman per toko: slug toko -> 'pickup' atau 'delivery'.
  final Map<String, String> _shipping = {};
  String? _payment;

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
      final checkout = await _service.fetchCheckout();
      if (!mounted) return;
      setState(() => _checkout = checkout);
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

  /// Mengembalikan pesan pertama jika pilihan belum lengkap, atau null jika sudah lengkap.
  String? _missingChoice(CheckoutSummary checkout) {
    if (!checkout.profileComplete) {
      return 'Please complete your profile before checkout.';
    }
    for (final store in checkout.stores) {
      if (!_shipping.containsKey(store.slug)) {
        return 'Please select a shipping option for ${store.name}.';
      }
    }
    if (_payment == null) {
      return 'Please select a payment method.';
    }
    return null;
  }

  Future<void> _submit(CheckoutSummary checkout) async {
    if (_submitting) return;

    final missing = _missingChoice(checkout);
    if (missing != null) {
      _showMessage(missing);
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = await _service.submitCheckout(
        shipping: Map<String, String>.of(_shipping),
        payment: _payment!,
      );
      if (!mounted) return;
      await _showSuccess(result);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on CartException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
      // Keranjang bisa berubah di server (misalnya produk sudah disewa orang lain).
      await _load();
    } catch (_) {
      if (!mounted) return;
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showSuccess(CheckoutResult result) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: CartColors.card,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text('Success', style: TextStyle(color: Colors.white)),
        content: Text(
          '${result.message}\nTotal ${result.totalDisplay}',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK', style: TextStyle(color: CartColors.addDay)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CartColors.background,
      appBar: AppBar(
        backgroundColor: CartColors.header,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to cart',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.primary100, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(bounds),
          child: const Text(
            'Checkout',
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
      body: _buildBody(),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildBody() {
    final checkout = _checkout;

    if (_loading && checkout == null) {
      return const Center(
        child: CircularProgressIndicator(color: CartColors.accentEnd),
      );
    }
    if (_error != null && checkout == null) {
      return _CheckoutErrorState(message: _error!, onRetry: _load);
    }
    if (checkout == null) {
      return const SizedBox.shrink();
    }
    if (checkout.isEmpty) {
      return const Center(
        child: Text(
          'No items selected for checkout.',
          style: TextStyle(color: CartColors.muted),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _AddressCard(info: checkout.userInfo),
        if (!checkout.profileComplete)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Please complete your profile with your name, phone number, and city before checkout.',
              style: TextStyle(color: CartColors.warning, fontSize: 13),
            ),
          ),
        for (final store in checkout.stores)
          _StoreCard(
            store: store,
            shipping: _shipping[store.slug],
            enabled: !_submitting,
            onShippingChanged: (value) =>
                setState(() => _shipping[store.slug] = value),
          ),
        _SummaryCard(
          checkout: checkout,
          payment: _payment,
          enabled: !_submitting,
          onPaymentChanged: (value) => setState(() => _payment = value),
        ),
      ],
    );
  }

  Widget? _buildBottomBar() {
    final checkout = _checkout;
    if (_loading || checkout == null || checkout.isEmpty) return null;

    final missing = _missingChoice(checkout);
    final canSubmit = missing == null && !_submitting;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(color: CartColors.header),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (missing != null && !_submitting) ...[
              Text(
                missing,
                textAlign: TextAlign.center,
                style: const TextStyle(color: CartColors.warning, fontSize: 13),
              ),
              const SizedBox(height: 10),
            ],
            _FullWidthButton(
              label: _submitting ? 'Processing...' : 'Checkout',
              onPressed: canSubmit ? () => _submit(checkout) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol lebar penuh: gradasi saat aktif, ungu redup saat belum bisa ditekan.
class _FullWidthButton extends StatelessWidget {
  const _FullWidthButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: enabled ? CartColors.gradient : null,
        color: enabled ? null : const Color(0xFF4A1A58),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: enabled ? Colors.white : const Color(0x99FFFFFF),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckoutErrorState extends StatelessWidget {
  const _CheckoutErrorState({required this.message, required this.onRetry});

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

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.info});

  final CheckoutUserInfo info;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CartColors.card,
        border: Border.all(color: CartColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Shipping Address',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 1,
            decoration: const BoxDecoration(gradient: CartColors.gradient),
          ),
          const SizedBox(height: 10),
          Text(
            '${info.name} | ${info.phone}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            info.address,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({
    required this.store,
    required this.shipping,
    required this.enabled,
    required this.onShippingChanged,
  });

  final CheckoutStore store;
  final String? shipping;
  final bool enabled;
  final ValueChanged<String> onShippingChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CartColors.card,
        border: Border.all(color: CartColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            store.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 1,
            decoration: const BoxDecoration(gradient: CartColors.gradient),
          ),
          for (final item in store.items) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 80,
                  height: 100,
                  child: Image.network(
                    item.image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(
                          color: Color(0xFF3A1450),
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: Colors.white54,
                          ),
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.priceDisplay}/Day',
                        style: const TextStyle(
                          color: CartColors.price,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.days} day(s) | Subtotal ${item.subtotalDisplay}',
                        style: const TextStyle(
                          color: CartColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      if (item.size.isNotEmpty)
                        Text(
                          'Size ${item.size}',
                          style: const TextStyle(
                            color: CartColors.muted,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'SHIPPING OPTION',
            style: TextStyle(
              color: CartColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          _OptionTile(
            title: 'Pick up in person',
            subtitle: 'Pick up directly at the pickup location',
            selected: shipping == 'pickup',
            enabled: enabled,
            onTap: () => onShippingChanged('pickup'),
          ),
          const SizedBox(height: 8),
          _OptionTile(
            title: 'Delivery',
            subtitle: 'Shipping is arranged by the buyer. We recommend using an online driver app such as Gojek or Grab.',
            selected: shipping == 'delivery',
            enabled: enabled,
            onTap: () => onShippingChanged('delivery'),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.checkout,
    required this.payment,
    required this.enabled,
    required this.onPaymentChanged,
  });

  final CheckoutSummary checkout;
  final String? payment;
  final bool enabled;
  final ValueChanged<String> onPaymentChanged;

  String _paymentTitle(String value) => value == 'qris' ? 'QRIS' : 'Tunai';

  String _paymentSubtitle(String value) =>
      value == 'qris' ? 'All e-wallet and m-banking' : 'Cash on delivery';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CartColors.card,
        border: Border.all(color: CartColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Checkout Summary',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          for (final store in checkout.stores)
            for (final item in store.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Text(
                      item.subtotalDisplay,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 4),
          Container(
            height: 1,
            decoration: const BoxDecoration(gradient: CartColors.gradient),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                checkout.totalDisplay,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'PAYMENT METHOD',
            style: TextStyle(
              color: CartColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          for (final method in checkout.paymentMethods) ...[
            _OptionTile(
              title: _paymentTitle(method),
              subtitle: _paymentSubtitle(method),
              selected: payment == method,
              enabled: enabled,
              onTap: () => onPaymentChanged(method),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? _selectedFill : Colors.transparent,
          border: Border.all(
            color: selected ? CartColors.accentEnd : Colors.white54,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(color: CartColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
