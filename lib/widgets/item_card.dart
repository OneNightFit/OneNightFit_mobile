import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/catalog/screens/catalog_screen.dart';
import 'package:onenightfit_mobile/screens/empty_page.dart';
import 'package:onenightfit_mobile/features/inspo/screens/inspo_screen.dart';
import 'package:onenightfit_mobile/features/cart/screens/cart_screen.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';

class ItemHomepage {
  final String name;
  final IconData icon;

  ItemHomepage(this.name, this.icon);
}

class ItemCard extends StatelessWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.name == "Logout"
          ? Colors.red
          : Theme.of(context).colorScheme.secondary,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          if (item.name != "Catalog") {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text("Kamu telah menekan tombol ${item.name}!"),
                ),
              );
          }

          if (item.name == "Inspo") {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const InspoScreen()),
            );
          } else if (item.name == "Catalog") {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CatalogScreen()),
            );
          } else if (item.name == "Cart") {
            if (AuthService.isLoggedIn && AuthService.isBuyer) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            }
          } else if (item.name != "Logout") { 
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EmptyPage(title: item.name),
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: Colors.white, size: 30.0),
                const Padding(padding: EdgeInsets.all(3)),
                Text(
                  item.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
