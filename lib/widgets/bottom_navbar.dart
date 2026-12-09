import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/auth/screens/login_screen.dart';
import 'package:onenightfit_mobile/features/cart/screens/cart_screen.dart';
import 'package:onenightfit_mobile/features/catalog/screens/catalog_screen.dart';
import 'package:onenightfit_mobile/features/inspo/screens/inspo_screen.dart';
import 'package:onenightfit_mobile/features/profile/screens/profile_screen.dart';
import 'package:onenightfit_mobile/screens/home_screen.dart';

enum BottomNavDestination { home, profile, login, inspo, catalog, cart }

class BottomNavbar extends StatelessWidget {
  const BottomNavbar({super.key, required this.currentDestination});

  final BottomNavDestination currentDestination;

  void _navigate(BuildContext context, BottomNavDestination destination) {
    if (destination == currentDestination) return;

    final Widget page = switch (destination) {
      BottomNavDestination.home => const HomeScreen(),
      BottomNavDestination.profile => const ProfileScreen(),
      BottomNavDestination.login => const LoginScreen(),
      BottomNavDestination.inspo => const InspoScreen(),
      BottomNavDestination.catalog => const CatalogScreen(),
      BottomNavDestination.cart => const CartScreen(),
    };

    final route = MaterialPageRoute<void>(builder: (_) => page);
    if (destination == BottomNavDestination.profile ||
        destination == BottomNavDestination.login) {
      Navigator.push(context, route);
    } else {
      Navigator.pushReplacement(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final destinations = <(BottomNavDestination, IconData, IconData, String)>[
      (BottomNavDestination.home, Icons.home_outlined, Icons.home, 'Home'),
      if (AuthService.isLoggedIn)
        (
          BottomNavDestination.profile,
          Icons.person_outline,
          Icons.person,
          'Profile',
        )
      else
        (
          BottomNavDestination.login,
          Icons.login,
          Icons.login,
          'Login / Sign Up',
        ),
      (
        BottomNavDestination.inspo,
        Icons.dashboard_outlined,
        Icons.dashboard,
        'Inspo',
      ),
      (
        BottomNavDestination.catalog,
        Icons.checkroom_outlined,
        Icons.checkroom,
        'Catalog',
      ),
      if (AuthService.isLoggedIn && AuthService.isBuyer)
        (
          BottomNavDestination.cart,
          Icons.shopping_cart_outlined,
          Icons.shopping_cart,
          'Cart',
        ),
    ];

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: colors.primary,
          border: Border(top: BorderSide(color: colors.primaryContainer)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final (destination, icon, selectedIcon, label) in destinations)
              IconButton(
                onPressed: () => _navigate(context, destination),
                tooltip: label,
                icon: destination == currentDestination
                    ? Container(
                        width: 60,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary700,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(selectedIcon, color: colors.onPrimary),
                      )
                    : Icon(
                        icon,
                        color: colors.onPrimary.withValues(alpha: 0.72),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
