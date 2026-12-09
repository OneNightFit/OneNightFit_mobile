import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/auth/screens/login_screen.dart';
import 'package:onenightfit_mobile/features/catalog/screens/my_wishlist_screen.dart';
import 'package:onenightfit_mobile/features/profile/models/profile_model.dart';
import 'package:onenightfit_mobile/features/profile/screens/change_password_screen.dart';
import 'package:onenightfit_mobile/features/profile/screens/edit_profile_screen.dart';
import 'package:onenightfit_mobile/features/profile/screens/my_post_screen.dart';
import 'package:onenightfit_mobile/features/profile/screens/rentals_screen.dart';
import 'package:onenightfit_mobile/features/profile/screens/shop_report_screen.dart';
import 'package:onenightfit_mobile/features/profile/services/profile_service.dart';
import 'package:onenightfit_mobile/widgets/bottom_navbar.dart';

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

  void _reloadProfile() {
    setState(() {
      _profileFuture = ProfileService.getProfile();
    });
  }

  Future<void> _handleLogout() async {
    await ProfileService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _openEditProfile(UserProfile profile) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(profile: profile),
      ),
    );
    if (updated == true) {
      _reloadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _reloadProfile,
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavbar(
        currentDestination: BottomNavDestination.profile,
      ),
      body: FutureBuilder<UserProfile>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat profil:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _reloadProfile,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final profile = snapshot.data!;
          final isSeller =
              profile.isSeller || profile.role.toLowerCase() == 'seller';
          final isCheckoutDataIncomplete = !isSeller &&
              (profile.phoneNumber.trim().isEmpty ||
                  profile.city.trim().isEmpty);

          return RefreshIndicator(
            onRefresh: () async => _reloadProfile(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildHeaderCard(profile, isSeller),
                const SizedBox(height: 16),
                if (isCheckoutDataIncomplete) ...[
                  _buildCheckoutRequiredBanner(profile),
                  const SizedBox(height: 16),
                ],
                _buildDetailsCard(profile, isSeller),
                const SizedBox(height: 16),
                _buildMenuCard(profile, isSeller),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCheckoutRequiredBanner(UserProfile profile) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary850,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.secondary300.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: AppColors.secondary300,
                size: 20,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Lengkapi Phone Number dan City terlebih dahulu agar dapat melakukan penyewaan.',
                  style: TextStyle(
                    color: AppColors.secondary0,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _openEditProfile(profile),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Lengkapi Sekarang'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.secondary300,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(UserProfile profile, bool isSeller) {
    final fullName = '${profile.firstName} ${profile.lastName}'.trim();
    final displayName = fullName.isNotEmpty ? fullName : profile.username;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: Theme.of(context).colorScheme.primary
                  .withValues(alpha: 0.2),
              child: Icon(
                isSeller ? Icons.storefront : Icons.person,
                size: 36,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              displayName,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '@${profile.username}',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Colors.grey),
            ),
            if (isSeller && profile.shopName.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                profile.shopName,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 10),
            Chip(
              label: Text(
                isSeller ? 'SELLER' : 'BUYER',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(UserProfile profile, bool isSeller) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                isSeller
                    ? 'Informasi Toko & Kontak'
                    : 'Informasi Pribadi & Preferensi',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            if (isSeller) ...[
              _buildInfoTile(
                icon: Icons.storefront_outlined,
                label: 'Shop Name',
                value: profile.shopName.isNotEmpty ? profile.shopName : '-',
              ),
              _buildInfoTile(
                icon: Icons.description_outlined,
                label: 'Shop Description',
                value: profile.shopDescription.isNotEmpty
                    ? profile.shopDescription
                    : '-',
              ),
            ],
            _buildInfoTile(
              icon: Icons.email_outlined,
              label: 'Email',
              value: profile.email.isNotEmpty ? profile.email : '-',
            ),
            _buildInfoTile(
              icon: Icons.phone_outlined,
              label: 'Phone Number',
              value: profile.phoneNumber.isNotEmpty ? profile.phoneNumber : '-',
            ),
            _buildInfoTile(
              icon: Icons.location_on_outlined,
              label: 'City',
              value: profile.city.isNotEmpty ? profile.address : '-',
            ),
            if (!isSeller) ...[
              _buildInfoTile(
                icon: Icons.checkroom_outlined,
                label: 'Preferred Clothing Size',
                value: profile.clothingSize.isNotEmpty
                    ? profile.clothingSize
                    : '-',
              ),
              _buildInfoTile(
                icon: Icons.style_outlined,
                label: 'Style Preferences',
                value: profile.resolvedStyles.isNotEmpty
                    ? profile.resolvedStyles.join(', ')
                    : '-',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(UserProfile profile, bool isSeller) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          if (isSeller)
            ListTile(
              leading: const Icon(Icons.bar_chart_rounded),
              title: const Text('Shop Report'),
              subtitle: const Text('Lihat ringkasan pendapatan & produk toko'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ShopReportScreen()),
                );
              },
            )
          else ...[
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined),
              title: const Text('My Rentals'),
              subtitle: const Text('Lihat riwayat & status penyewaan'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RentalsScreen()),
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: const Text('My Wishlist'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyWishlistScreen()),
                );
              },
            ),
          ],
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.grid_view_outlined),
            title: const Text('My Post'),
            subtitle: const Text('Lihat dan kelola postingan inspo kamu'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyPostsScreen()),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit Profile'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openEditProfile(profile),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Change Password'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text(
              'Log Out',
              style: TextStyle(color: Colors.redAccent),
            ),
            onTap: _handleLogout,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return ListTile(
      dense: true,
      leading: Icon(icon, size: 22),
      title: Text(
        label,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }
}