import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/catalog/screens/catalog_screen.dart';
import 'package:onenightfit_mobile/screens/home_screen.dart';
import 'package:onenightfit_mobile/screens/empty_page.dart';
import 'package:onenightfit_mobile/features/inspo/screens/inspo_screen.dart';
import 'package:onenightfit_mobile/features/auth/screens/login_screen.dart';
import 'package:onenightfit_mobile/features/profile/screens/profile_screen.dart';
import 'package:onenightfit_mobile/features/profile/services/profile_service.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/features/cart/screens/cart_screen.dart';
import 'package:onenightfit_mobile/screens/home_screen.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: colors.primary),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OneNightFit',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'InstrumentSerif',
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Your style, yours. Sewa outfit untuk semalam!',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontFamily: 'Manrope',
                    fontWeight: FontWeight(500),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            },
          ),
        if (AuthService.isLoggedIn)
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        if (!AuthService.isLoggedIn)
          ListTile(
            leading: const Icon(Icons.login),
            title: const Text('Login / Sign Up'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
          if (AuthService.isLoggedIn)
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
          if (!AuthService.isLoggedIn)
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Login / Sign Up'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
            ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Inspo', style: TextStyle(fontFamily: 'Manrope')),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const InspoScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.checkroom_outlined),
            title: const Text(
              'Catalog',
              style: TextStyle(fontFamily: 'Manrope'),
            ),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const CatalogScreen()),
              );
            },
          ),
          if (AuthService.isLoggedIn && AuthService.isBuyer)
            ListTile(
              leading: const Icon(Icons.shopping_cart_outlined),
              title: const Text(
                'Cart',
                style: TextStyle(fontFamily: 'Manrope'),
              ),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const CartScreen()),
                );
              },
            ),
          const Divider(),
          if (AuthService.isLoggedIn) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Log Out',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: () async {
                Navigator.pop(context);
                await ProfileService.logout();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
