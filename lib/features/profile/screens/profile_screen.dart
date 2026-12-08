import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/auth/screens/login_screen.dart';
import 'package:onenightfit_mobile/features/auth/widgets/auth_widget.dart';
import 'package:onenightfit_mobile/features/profile/models/profile_model.dart';
import 'package:onenightfit_mobile/features/profile/screens/change_password_screen.dart';
import 'package:onenightfit_mobile/features/profile/screens/edit_profile_screen.dart';
import 'package:onenightfit_mobile/features/profile/screens/rentals_screen.dart';
import 'package:onenightfit_mobile/features/profile/screens/shop_report_screen.dart';
import 'package:onenightfit_mobile/features/profile/services/profile_service.dart';
import 'package:onenightfit_mobile/widgets/left_drawer.dart';
import 'package:onenightfit_mobile/features/profile/screens/my_post_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<UserProfile> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = ProfileService.getProfile();
  }

  Future<void> _refreshProfile() async {
    setState(() {
      _profileFuture = ProfileService.getProfile();
    });
    await _profileFuture;
  }

  Future<void> _handleLogout() async {
    await ProfileService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.gray4, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'Not yet',
              style: const TextStyle(
                color: AppColors.orange0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFitBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.orange95,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.purple3.withValues(alpha: 0.45)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.orange1, fontSize: 11),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.orange0,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OneNightFit'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: FutureBuilder<UserProfile>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.orange4),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.orange1),
                    ),
                    const SizedBox(height: 16),
                    OnfGradientButton(
                      label: 'Retry',
                      onPressed: _refreshProfile,
                    ),
                  ],
                ),
              ),
            );
          }

          final p = snapshot.data!;
          return RefreshIndicator(
            color: AppColors.orange4,
            onRefresh: _refreshProfile,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Header a-head
                OnfPanel(
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          gradient: AppColors.buttonGradient,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p.initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.purple7,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.purple2),
                              ),
                              child: Text(
                                p.isSeller ? 'Seller' : 'Buyer',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.purple0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              p.displayName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.orange0,
                              ),
                            ),
                            if (p.email.isNotEmpty)
                              Text(
                                p.email,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.orange3,
                                ),
                              ),
                            if (p.isSeller && p.shopName.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  p.shopName,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.gray1,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Navigasi Tab a-tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Chip(
                        label: Text('Profile'),
                        backgroundColor: AppColors.orange0,
                        labelStyle: TextStyle(
                          color: AppColors.purple8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ActionChip(
                        label: const Text('My Post'),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyPostsScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (p.isSeller)
                        ActionChip(
                          label: const Text('Shop Report'),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ShopReportScreen(),
                            ),
                          ),
                        )
                      else
                        ActionChip(
                          label: const Text('Rentals'),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RentalsScreen(),
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      ActionChip(
                        label: const Text('Edit Profile'),
                        onPressed: () async {
                          final updated = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditProfileScreen(profile: p),
                            ),
                          );
                          if (updated == true) _refreshProfile();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Judul "Your Profile"
                Row(
                  children: [
                    Text(
                      'Your ',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    OnfGradientText(
                      'Profile',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                if (p.isSeller) ...[
                  OnfPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Shop',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.orange1,
                          ),
                        ),
                        const Divider(color: AppColors.purple7),
                        _buildInfoRow('Shop name', p.shopName),
                        _buildInfoRow('About the shop', p.shopDescription),
                        _buildInfoRow('Location', p.city),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                OnfPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Contact',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.orange1,
                        ),
                      ),
                      const Divider(color: AppColors.purple7),
                      _buildInfoRow('Email', p.email),
                      _buildInfoRow(
                        p.isSeller ? 'Phone / WhatsApp' : 'Phone',
                        p.phoneNumber,
                      ),
                      if (!p.isSeller) _buildInfoRow('City', p.city),
                    ],
                  ),
                ),

                if (!p.isSeller) ...[
                  const SizedBox(height: 14),
                  OnfPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fit',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.orange1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildFitBox(
                              'Size',
                              p.clothingSize.isNotEmpty ? p.clothingSize : '-',
                            ),
                            const SizedBox(width: 8),
                            _buildFitBox(
                              'Height',
                              p.heightCm != null ? '${p.heightCm} cm' : '-',
                            ),
                            const SizedBox(width: 8),
                            _buildFitBox(
                              'Chest',
                              p.chestCm != null ? '${p.chestCm} cm' : '-',
                            ),
                            const SizedBox(width: 8),
                            _buildFitBox(
                              'Waist',
                              p.waistCm != null ? '${p.waistCm} cm' : '-',
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Favorite Style',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.orange1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (p.resolvedStyles.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: p.resolvedStyles
                                .map((s) => Chip(label: Text(s)))
                                .toList(),
                          )
                        else
                          const Text(
                            'No favorite style yet.',
                            style: TextStyle(color: AppColors.gray4),
                          ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 18),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.orange3,
                    side: const BorderSide(color: AppColors.purple3),
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.lock_reset),
                  label: const Text('Change password'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}