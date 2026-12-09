import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onenightfit_mobile/features/catalog/screens/catalog_screen.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/screens/bookmarks_screen.dart';
import 'package:onenightfit_mobile/features/inspo/screens/inspo_detail_screen.dart';
import 'package:onenightfit_mobile/features/inspo/services/inspo_services.dart';
import 'package:onenightfit_mobile/features/inspo/widgets/inspo_card.dart';
import 'package:onenightfit_mobile/screens/inspo_form.dart';
import 'package:onenightfit_mobile/widgets/bottom_navbar.dart';
import 'package:onenightfit_mobile/widgets/gradient_button.dart';
import 'package:onenightfit_mobile/widgets/app_network_image.dart';

class InspoScreen extends StatefulWidget {
  const InspoScreen({super.key});

  @override
  State<InspoScreen> createState() => _InspoScreenState();
}

class _InspoScreenState extends State<InspoScreen> {
  static const _bannerPostId = 28;
  static const _bannerLabel = 'NEW ARRIVAL';
  static const _bannerTitle = 'Gold Satin Dress';
  static const _bannerDesc =
      'Tampil standout semalam tanpa perlu beli. Sewa outfit pilihan ONF '
      'untuk pesta, acara spesial, atau sekadar hangout. Semua sudah dicuci '
      'bersih, siap pakai, dan tinggal dikembalikan besok.';

  static const _fixedFilters = ['Terbaru', 'Terpopuler'];

  final _service = InspoService();
  final _searchCtrl = TextEditingController();

  List<InspoPost> _posts = [];
  bool _loading = true;
  Object? _error;
  String _filter = 'Terbaru';
  String? _bannerUrl;

  @override
  void initState() {
    super.initState();
    _load();
    _loadBanner();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final data = await _service.fetchPosts(q: _searchCtrl.text);
      if (!mounted) return;
      setState(() {
        _posts = data;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadBanner() async {
    try {
      final post = await _service.fetchPost(_bannerPostId);
      if (!mounted) return;
      setState(() => _bannerUrl = post.imageUrl);
    } catch (e) {
      debugPrint('Banner gagal dimuat: $e');
    }
  }

  Future<void> _refresh() async {
    await Future.wait([_load(showSpinner: false), _loadBanner()]);
  }

  List<String> get _filters {
    final seen = <String>{};
    final result = <String>[];
    for (final p in _posts) {
      final names = [...p.categories, if (p.category.isNotEmpty) p.category];
      for (final n in names) {
        final name = n.trim();
        if (name.isNotEmpty && seen.add(name.toLowerCase())) {
          result.add(name);
        }
      }
    }
    return [..._fixedFilters, ...result];
  }

  String get _activeFilter {
    final exists = _filters.any(
      (f) => f.toLowerCase() == _filter.toLowerCase(),
    );
    return exists ? _filter : 'Terbaru';
  }

  List<InspoPost> get _visible {
    final active = _activeFilter;
    final list = [..._posts];
    if (active == 'Terbaru') {
      list.sort((a, b) => b.id.compareTo(a.id));
      return list;
    }
    if (active == 'Terpopuler') {
      list.sort((a, b) {
        final byLike = b.likeCount.compareTo(a.likeCount);
        return byLike != 0 ? byLike : b.id.compareTo(a.id);
      });
      return list;
    }
    final f = active.toLowerCase();
    return list
        .where(
          (p) =>
              p.category.trim().toLowerCase() == f ||
              p.categories.any((c) => c.trim().toLowerCase() == f),
        )
        .toList();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _openBookmarks() {
    if (!AuthService.isLoggedIn) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Kamu harus login dulu.')));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BookmarksScreen()),
    );
  }

  Future<void> _openPostDetail(int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => InspoDetailScreen(postId: id)),
    );
    if (mounted) {
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspo'),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      bottomNavigationBar: const BottomNavbar(
        currentDestination: BottomNavDestination.inspo,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (context) => const InspoFormPage()),
          );
          if (added == true) {
            _refresh();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Upload'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildBanner()),
            SliverToBoxAdapter(child: _buildCategories()),
            ..._buildPosts(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _greeting(),
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.secondary0,
            ),
          ),
          Text(
            'Your Style, Yours',
            style: GoogleFonts.instrumentSerif(
              fontSize: 40,
              fontStyle: FontStyle.italic,
              color: AppColors.secondary0,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _load(),
                style: const TextStyle(color: AppColors.primary800),
                  decoration: InputDecoration(
                    hintText: 'Search styles, brands....',
                    hintStyle: const TextStyle(color: AppColors.neutral400),
                    filled: true,
                    fillColor: AppColors.secondary0,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search, color: AppColors.primary800),
                      onPressed: () => _load(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Bookmarks',
                icon: const Icon(Icons.bookmark_border),
                style: IconButton.styleFrom(
                  foregroundColor: AppColors.secondary0,
                  side: const BorderSide(color: AppColors.secondary0),
                ),
                onPressed: _openBookmarks,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary800,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.secondary0, width: 0.8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _bannerLabel,
                    style: GoogleFonts.manrope(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondary100,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _bannerTitle,
                    style: GoogleFonts.instrumentSerif(
                      fontSize: 24,
                      color: AppColors.secondary300,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _bannerDesc,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      height: 1.5,
                      color: AppColors.secondary100,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GradientButton(
                    label: 'Shell it now',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CatalogScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(width: 96, height: 170, child: _bannerImage()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bannerImage() {
    final placeholder = Container(
      color: AppColors.primary700,
      child: const Center(child: Icon(Icons.checkroom, size: 36)),
    );
    final url = _bannerUrl;
    if (url == null || url.isEmpty) return placeholder;
    return AppNetworkImage(url, fit: BoxFit.cover);
  }

  Widget _buildCategories() {
    final active = _activeFilter;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Categories',
            style: GoogleFonts.instrumentSerif(
              fontSize: 26,
              color: AppColors.secondary0,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _filters.map((f) {
              final selected = f.toLowerCase() == active.toLowerCase();
              return ChoiceChip(
                label: Text(f),
                selected: selected,
                showCheckmark: false,
                selectedColor: AppColors.primary0,
                labelStyle: TextStyle(
                  color: selected ? AppColors.primary800 : AppColors.secondary0,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _filter = f),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPosts() {
    if (_loading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      ];
    }

    if (_error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$_error', textAlign: TextAlign.center),
                const SizedBox(height: 8),
                TextButton(onPressed: _load, child: const Text('Coba lagi')),
              ],
            ),
          ),
        ),
      ];
    }

    final items = _visible;
    if (items.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text('Tidak ada inspo ditemukan.')),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.65,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => GestureDetector(
              onTap: () => _openPostDetail(items[i].id),
              child: InspoCard(post: items[i]),
            ),
            childCount: items.length,
          ),
        ),
      ),
    ];
  }
}
