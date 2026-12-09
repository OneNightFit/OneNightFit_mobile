import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/cart/models/cart_model.dart';

const int cartMinDays = 1;
const int cartMaxDays = 30;

class CartColors {
  static const background = Color(0xFF1C0820);
  static const header = Color(0xFF2A0A2F);
  static const card = Color(0xFF4A0E5E);
  static const cardBorder = Color(0xFF6A2A80);
  static const price = Color(0xFFF6C9A6);
  static const addDay = Color(0xFFFFBF99);
  static const stepperText = Color(0xFF1C0820);
  static const sizeBadge = Color(0xFFB55FC4);
  static const delete = Color(0xFFB8383A);
  static const muted = Color(0xFFD9C8E0);
  static const warning = Color(0xFFFF8A8A);
  static const accentStart = Color(0xFFF4A261);
  static const accentEnd = Color(0xFFC77DCF);
  static const gradient = LinearGradient(colors: [accentStart, accentEnd]);
}

class CartGradientButton extends StatelessWidget {
  const CartGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: CartColors.gradient),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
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

class CartStoreHeader extends StatelessWidget {
  const CartStoreHeader({
    super.key,
    required this.store,
    required this.enabled,
    required this.onChanged,
  });

  final CartStore store;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  /// Memilih semua item jika belum semuanya terpilih, lalu membatalkan jika sudah.
  void _toggle() => onChanged(!store.allSelected);

  @override
  Widget build(BuildContext context) {
    final value = store.allSelected
        ? true
        : (store.someSelected ? null : false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? _toggle : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 2),
            child: Row(
              children: [
                // IgnorePointer agar tap pada checkbox diteruskan ke GestureDetector di atas.
                IgnorePointer(
                  child: Checkbox(
                    value: value,
                    tristate: true,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    side: const BorderSide(color: Colors.white70, width: 1.5),
                    activeColor: CartColors.accentEnd,
                    checkColor: Colors.white,
                    onChanged: enabled ? (_) => _toggle() : null,
                  ),
                ),
                Expanded(
                  child: Text(
                    store.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Garis tipis gradasi oranye sebagai pemisah antara nama toko dan produk.
        Container(
          height: 1,
          decoration: const BoxDecoration(gradient: CartColors.gradient),
        ),
      ],
    );
  }
}

class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.store,
    required this.storeEnabled,
    required this.onStoreChanged,
    required this.item,
    required this.busy,
    required this.onSelectedChanged,
    required this.onDaysChanged,
    required this.onRemove,
  });

  final CartStore store;
  final bool storeEnabled;
  final ValueChanged<bool> onStoreChanged;
  final CartItem item;
  final bool busy;
  final ValueChanged<bool> onSelectedChanged;
  final ValueChanged<int> onDaysChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final canEdit = item.available && !busy;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: CartColors.card,
        border: Border.all(color: CartColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: CartStoreHeader(
              store: store,
              enabled: storeEnabled,
              onChanged: onStoreChanged,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Checkbox(
                    value: item.selected,
                    side: const BorderSide(color: Colors.white70, width: 1.5),
                    activeColor: CartColors.accentEnd,
                    checkColor: Colors.white,
                    onChanged: canEdit
                        ? (value) => onSelectedChanged(value ?? false)
                        : null,
                  ),
                ),
                SizedBox(
                  width: 100,
                  height: 112,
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
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          RepaintBoundary(
                            child: FilledButton(
                              key: ValueKey('delete-${item.id}'),
                              onPressed: onRemove,
                              style: FilledButton.styleFrom(
                                backgroundColor: CartColors.delete,
                                foregroundColor: Colors.white,
                                visualDensity: VisualDensity.compact,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.zero,
                                ),
                              ),
                              child: const Text('Delete'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (item.available)
                        Text(
                          '${item.priceDisplay}/Day',
                          style: const TextStyle(
                            color: CartColors.price,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else
                        const Text(
                          'Currently unavailable',
                          style: TextStyle(
                            color: CartColors.warning,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (item.size.isNotEmpty) _SizeBadge(size: item.size),
                          const Spacer(),
                          const Text(
                            'Add Day',
                            style: TextStyle(
                              color: CartColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _DayStepper(
                            days: item.days,
                            enabled: canEdit,
                            onChanged: onDaysChanged,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SizeBadge extends StatelessWidget {
  const _SizeBadge({required this.size});

  final String size;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'size',
          style: TextStyle(color: CartColors.muted, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          color: CartColors.sizeBadge,
          child: Text(
            size,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _DayStepper extends StatelessWidget {
  const _DayStepper({
    required this.days,
    required this.enabled,
    required this.onChanged,
  });

  final int days;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final label = days == 1 ? '1 Day' : '$days Days';

    return Container(
      decoration: const BoxDecoration(color: CartColors.addDay),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove,
            onPressed: enabled && days > cartMinDays
                ? () => onChanged(days - 1)
                : null,
          ),
          Text(
            label,
            style: const TextStyle(
              color: CartColors.stepperText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          _StepButton(
            icon: Icons.add,
            onPressed: enabled && days < cartMaxDays
                ? () => onChanged(days + 1)
                : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      padding: EdgeInsets.zero,
      color: CartColors.stepperText,
      disabledColor: CartColors.stepperText.withValues(alpha: 0.35),
      icon: Icon(icon, size: 18),
      onPressed: onPressed,
    );
  }
}

class CartRecommendationSection extends StatelessWidget {
  const CartRecommendationSection({
    super.key,
    required this.items,
    required this.onProductTap,
  });

  final List<CartRecommendation> items;
  final ValueChanged<CartRecommendation> onProductTap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RECOMMENDATION',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'From User to User, Elevate your look with inspiration from others!',
            style: TextStyle(color: CartColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 210,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) => _RecommendationCard(
                item: items[index],
                onTap: () => onProductTap(items[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.item, required this.onTap});

  final CartRecommendation item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      child: Material(
        color: CartColors.card,
        borderRadius: BorderRadius.zero,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: CartColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 130,
                  height: 120,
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
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        item.storeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: CartColors.muted,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        item.priceDisplay,
                        style: const TextStyle(
                          color: CartColors.price,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Rating ${item.rating.toStringAsFixed(1)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
