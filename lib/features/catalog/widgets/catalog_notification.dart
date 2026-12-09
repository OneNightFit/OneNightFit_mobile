import 'dart:async';

import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';

OverlayEntry? _activeCatalogNotification;
Timer? _catalogNotificationTimer;

void showCatalogNotification(BuildContext context, String message) {
  final colors = Theme.of(context).colorScheme;
  final overlay = Overlay.of(context, rootOverlay: true);

  dismissCatalogNotification();
  final notificationKey = UniqueKey();
  final entry = OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.paddingOf(context).top + 12,
      left: 0,
      right: 0,
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOut,
        builder: (context, offset, child) =>
            FractionalTranslation(translation: offset, child: child),
        child: Dismissible(
          key: notificationKey,
          direction: DismissDirection.up,
          onDismissed: (_) => dismissCatalogNotification(),
          child: Center(
            child: SizedBox(
              width: MediaQuery.sizeOf(context).width * 0.7,
              child: Material(
                color: AppColors.secondary200,
                elevation: 6,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          message,
                          style: TextStyle(color: colors.onInverseSurface),
                        ),
                      ),
                      IconButton(
                        onPressed: dismissCatalogNotification,
                        tooltip: 'Dismiss notification',
                        icon: Icon(
                          Icons.close,
                          color: colors.onInverseSurface,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  _activeCatalogNotification = entry;
  overlay.insert(entry);
  _catalogNotificationTimer = Timer(
    const Duration(seconds: 4),
    dismissCatalogNotification,
  );
}

void dismissCatalogNotification() {
  _catalogNotificationTimer?.cancel();
  _catalogNotificationTimer = null;

  final entry = _activeCatalogNotification;
  _activeCatalogNotification = null;
  if (entry == null) return;

  entry.remove();
  entry.dispose();
}
