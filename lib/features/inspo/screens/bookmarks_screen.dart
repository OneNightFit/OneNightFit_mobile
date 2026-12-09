import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/screens/inspo_detail_screen.dart';
import 'package:onenightfit_mobile/features/inspo/services/inspo_services.dart';
import 'package:onenightfit_mobile/features/inspo/widgets/bookmark_card.dart';
import 'package:onenightfit_mobile/widgets/gradient_button.dart';

enum BookmarkSort { newest, oldest, mostLiked }

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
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
    return ['Semua', ...result];
  }

  String get _activeFilter {
    final exists = _filters.any(
      (f) => f.toLowerCase() == _filter.toLowerCase(),
    );
    return exists ? _filter : 'Semua';
  }

  final _service = InspoService();

  List<InspoPost> _posts = [];
  bool _loading = true;
  Object? _error;
  String _filter = 'Semua';
  BookmarkSort _sort = BookmarkSort.newest;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool showSpinner = true}) async {
    if (!AuthService.isLoggedIn) {
      setState(() => _loading = false);
      return;
    }
    if (showSpinner) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final data = await _service.fetchBookmarks();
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

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  bool _matchesFilter(InspoPost p) {
    final active = _activeFilter;
    if (active == 'Semua') return true;
    final f = active.toLowerCase();
    return p.category.trim().toLowerCase() == f ||
        p.categories.any((c) => c.trim().toLowerCase() == f);
  }

  List<InspoPost> get _visible {
    var list = _posts.where(_matchesFilter).toList();
    switch (_sort) {
      case BookmarkSort.newest:
        break;
      case BookmarkSort.oldest:
        list = list.reversed.toList();
        break;
      case BookmarkSort.mostLiked:
        list.sort((a, b) => b.likeCount.compareTo(a.likeCount));
        break;
    }
    return list;
  }

  String _sortLabel(BookmarkSort s) {
    switch (s) {
      case BookmarkSort.newest:
        return 'Terbaru disimpan';
      case BookmarkSort.oldest:
        return 'Terlama disimpan';
      case BookmarkSort.mostLiked:
        return 'Paling disukai';
    }
  }

  Future<void> _remove(InspoPost post) async {
    final index = _posts.indexWhere((e) => e.id == post.id);
    if (index == -1) return;

    setState(() => _posts.removeAt(index));
    try {
      await _service.toggleBookmark(post.id);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _posts.insert(index > _posts.length ? _posts.length : index, post);
      });
      _toast('$e');
      return;
    }
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 4),
          content: Row(
            children: [
              const Expanded(child: Text('Dihapus dari tersimpan')),
              TextButton(
                onPressed: messenger.hideCurrentSnackBar,
                child: const Text('OK'),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'Urungkan',
            textColor: AppColors.primary0,
            onPressed: _undo(post),
          ),
        ),
      );
  }

  VoidCallback _undo(InspoPost post) {
    return () async {
      try {
        await _service.toggleBookmark(post.id);
        await _load(showSpinner: false);
      } catch (e) {
        if (mounted) _toast('$e');
      }
    };
  }

  Future<void> _open(InspoPost post) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InspoDetailScreen(postId: post.id),
      ),
    );
    if (mounted) {
      _load(showSpinner: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(showSpinner: false),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context)),
            ..._buildBody(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bookmarks', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 4),
          Text(
            '${_posts.length} Postingan  •  Hanya kamu yang dapat melihatnya',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((f) {
                final selected = f.toLowerCase() == _activeFilter.toLowerCase();
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: AppColors.primary0,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.primary800 : AppColors.secondary0,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          PopupMenuButton<BookmarkSort>(
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (context) => BookmarkSort.values
                .map((s) => PopupMenuItem(value: s, child: Text(_sortLabel(s))))
                .toList(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.secondary100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _sortLabel(_sort),
                    style: const TextStyle(
                      color: AppColors.primary800,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 16,
                    color: AppColors.primary800,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context) {
    if (_loading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (!AuthService.isLoggedIn) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyState(
            title: 'Kamu belum login',
            subtitle: 'Login dulu untuk melihat outfit yang kamu simpan.',
          ),
        ),
      ];
    }

    if (_error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyState(
            title: 'Gagal memuat',
            subtitle: '$_error',
            buttonLabel: 'Coba lagi',
            onPressed: _load,
          ),
        ),
      ];
    }

    final items = _visible;
    if (items.isEmpty) {
      final filtered = _posts.isNotEmpty;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyState(
            title: filtered
                ? 'Tidak ada outfit di kategori ini'
                : 'Belum ada outfit disini',
            subtitle: filtered ? 'Coba pilih kategori lain.' : 'Tekan ikon bookmark pada postingan favoritmu untuk menyimpannya di sini.',
            buttonLabel: filtered ? null : 'Jelajahi inspo',
            onPressed: filtered ? null : () => Navigator.pop(context),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.62,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => BookmarkCard(
              post: items[i],
              onTap: () => _open(items[i]),
              onRemove: () => _remove(items[i]),
            ),
            childCount: items.length,
          ),
        ),
      ),
    ];
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  const _EmptyState({
    required this.title,
    required this.subtitle,
    this.buttonLabel,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.primary800,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.bookmark_border, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
          if (buttonLabel != null && onPressed != null) ...[
            const SizedBox(height: 16),
            GradientButton(label: buttonLabel!, onPressed: onPressed!),
          ],
        ],
      ),
    );
  }
}
