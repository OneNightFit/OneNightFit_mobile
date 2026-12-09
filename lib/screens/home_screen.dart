import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/auth/screens/login_screen.dart';
import 'package:onenightfit_mobile/features/cart/screens/cart_screen.dart';
import 'package:onenightfit_mobile/features/catalog/screens/catalog_screen.dart';
import 'package:onenightfit_mobile/features/inspo/screens/inspo_screen.dart';
import 'package:onenightfit_mobile/features/profile/screens/profile_screen.dart';
import 'package:onenightfit_mobile/widgets/bottom_navbar.dart';
import 'package:onenightfit_mobile/widgets/gradient_button.dart';

class HomeAssets {
  static const rentModel = 'assets/images/whatsin-rent.png';
  static const inspoModel = 'assets/images/whatsin-inspo.png';
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _sheetOverlap = 28;

  Future<void> _go(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
    if (mounted) {
      setState(() {}); 
    }
  }

  @override
  Widget build(BuildContext context) {
    final heroHeight = (MediaQuery.of(context).size.height * 0.34)
        .clamp(260.0, 360.0)
        .toDouble();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary800,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: false,
        title: Image.asset(
          'assets/logo/logo.png',
          height: 40,
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
        ),
      ),
      bottomNavigationBar: const BottomNavbar(
        currentDestination: BottomNavDestination.home,
      ),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            _buildHero(heroHeight),
            Padding(
              padding: EdgeInsets.only(top: heroHeight - _sheetOverlap),
              child: _buildSheet(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(double height) {
    final big = GoogleFonts.instrumentSerif(fontSize: 120, height: 1);

    Widget outlined(Alignment alignment) {
      return ClipRect(
        child: Align(
          alignment: alignment,
          heightFactor: 0.5,
          child: FittedBox(
            fit: BoxFit.fitWidth,
            child: Text(
              'OneNightFit',
              style: big.copyWith(
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1.2
                  ..color = const Color(0x99FFE9F5),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primary600, AppColors.primary700, AppColors.primary800],
        ),
      ),

      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, _sheetOverlap),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: constraints.maxWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    outlined(Alignment.bottomCenter),
                    ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (rect) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFF0FA), Color(0xFFFFDCC8)],
                      ).createShader(rect),
                      child: FittedBox(
                        fit: BoxFit.fitWidth,
                        child: Text(
                          'OneNightFit',
                          style: big.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                    outlined(Alignment.topCenter),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSheet(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          _buildQuickMenu(),
          _buildExplore(),
          _buildCta(),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildQuickMenu() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _QuickItem(
            icon: Icons.checkroom_outlined,
            label: 'Catalog',
            onTap: () => _go(const CatalogScreen()),
          ),
          _QuickItem(
            icon: Icons.dashboard_outlined,
            label: 'Inspo',
            onTap: () => _go(const InspoScreen()),
          ),
          if (AuthService.isLoggedIn && AuthService.isBuyer)
            _QuickItem(
              icon: Icons.shopping_cart_outlined,
              label: 'Cart',
              onTap: () => _go(const CartScreen()),
            ),
          if (AuthService.isLoggedIn)
            _QuickItem(
              icon: Icons.person_outline,
              label: 'Profile',
              onTap: () => _go(const ProfileScreen()),
            )
          else
            _QuickItem(
              icon: Icons.login,
              label: 'Login',
              onTap: () => _go(const LoginScreen()),
            ),
        ],
      ),
    );
  }

  // Whats in Onf
  Widget _buildExplore() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Text(
                "What's in OneNightFit?",
                textAlign: TextAlign.center,
                style: GoogleFonts.instrumentSerif(
                  fontSize: 32,
                  color: AppColors.secondary300,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'OneNightFit is a platform that combines fashion rental and a '
                'vibrant community, making it easier for you to look good, '
                'spend less, and make a positive impact.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  height: 1.5,
                  color: AppColors.secondary0,
                ),
              ),
              const SizedBox(height: 28),
              _FeatureCard(
                label: 'OUTFIT RENTAL',
                title: 'Rent Your Look',
                description:
                    'Need an outfit for a special occasion? Rent it instead of '
                    'buying it. Get high-quality looks for a fraction of the cost.',
                cta: 'Explore Product',
                imageAsset: HomeAssets.rentModel,
                onTap: () => _go(const CatalogScreen()),
              ),
              const SizedBox(height: 20),
              _FeatureCard(
                label: 'OUTFIT INSPO COMMUNITY',
                title: 'Get Inspired',
                description:
                    'Discover new styles, share your own looks, and connect '
                    'with a community that loves fashion as much as you do.',
                cta: 'Explore Inspo',
                imageAsset: HomeAssets.inspoModel,
                onTap: () => _go(const InspoScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCta() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 56),
      child: Column(
        children: [
          Text.rich(
            TextSpan(
              style: GoogleFonts.instrumentSerif(fontSize: 34),
              children: const [
                TextSpan(
                  text: 'Wear More, ',
                  style: TextStyle(color: AppColors.secondary100),
                ),
                TextSpan(
                  text: 'Waste Less.',
                  style: TextStyle(color: AppColors.secondary300),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'By giving clothes more than one life, OneNightFit helps you enjoy '
            'fashion without unnecessary consumption. Better for your style, '
            'better for the planet.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 15,
              height: 1.5,
              color: AppColors.secondary0,
            ),
          ),
          const SizedBox(height: 24),
          GradientButton(
            label: 'Explore Now',
            onPressed: () => _go(const CatalogScreen()),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    const icons = [
      Icons.camera_alt_outlined,
      Icons.alternate_email,
      Icons.mail_outline,
      Icons.public,
    ];

    return Container(
      width: double.infinity,
      color: AppColors.primary800,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'OneNightFit',
                  style: GoogleFonts.instrumentSerif(
                    fontSize: 28,
                    color: Colors.white,
                  ),
                ),
              ),
              for (final icon in icons)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.secondary0),
                    ),
                    child: Icon(icon, size: 16, color: AppColors.secondary0),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '© OneNightFit 2026. All rights reserved.',
            style: GoogleFonts.manrope(fontSize: 12, color: AppColors.secondary100),
          ),
        ],
      ),
    );
  }
}

class _QuickItem extends StatelessWidget {
  const _QuickItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary800,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary300),
              ),
              child: Icon(icon, color: AppColors.secondary100),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 12,
                color: AppColors.secondary0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.label,
    required this.title,
    required this.description,
    required this.cta,
    required this.imageAsset,
    required this.onTap,
  });

  final String label;
  final String title;
  final String description;
  final String cta;
  final String imageAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5A0765), Color(0xFF260029)],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 96,
                  child: Image.asset(
                    imageAsset,
                    height: 150,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) => const Icon(
                      Icons.checkroom,
                      size: 56,
                      color: AppColors.secondary100,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          letterSpacing: 0.5,
                          color: AppColors.secondary0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        style: GoogleFonts.instrumentSerif(
                          fontSize: 30,
                          color: AppColors.secondary100,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.secondary0,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.arrow_circle_right_outlined,
                            size: 20,
                            color: AppColors.secondary0,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            cta,
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w700,
                              color: AppColors.secondary0,
                            ),
                          ),
                        ],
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
