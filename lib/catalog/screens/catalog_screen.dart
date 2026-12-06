import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/widgets/left_drawer.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
      body: const Center(
        child: Text(
          'Catalog screen',
          style: TextStyle(color: Color(0xFF807484)),
        ),
      ),
    );
  }
}
