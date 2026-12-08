import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/auth/widgets/auth_widget.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/screens/inspo_detail_screen.dart';
import 'package:onenightfit_mobile/features/inspo/services/inspo_services.dart';
import 'package:onenightfit_mobile/features/inspo/widgets/my_post_card.dart';
import 'package:onenightfit_mobile/screens/inspo_form.dart';

const _panelColor = Color(0xFF420645);

/// Halaman "My Post": postingan feeds milik user yang sedang login.
class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({super.key});

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen> {
  final _service = InspoService();
  late Future<List<InspoPost>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = _load();
  }

  /// Sumber datanya sama dengan feeds, lalu disaring berdasarkan pemilik.
  Future<List<InspoPost>> _load() async {
    final all = await _service.fetchPosts();
    return all.where((p) => p.isOwner).toList()
      ..sort((a, b) => b.id.compareTo(a.id));
  }

  Future<void> _refresh() async {
    final future = _load();
    setState(() {
      _postsFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // error ditampilkan oleh FutureBuilder
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _upload() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const InspoFormPage()),
    );
    if (added == true && mounted) {
      _toast('Postingan ditambahkan.');
      _refresh();
    }
  }

  Future<void> _edit(InspoPost post) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => InspoFormPage(post: post)),
    );
    if (updated == true && mounted) {
      _toast('Postingan diperbarui.');
      _refresh();
    }
  }

  Future<void> _delete(InspoPost post) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _panelColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Hapus postingan ini?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        content: const Text(
          'Postingan ini juga akan hilang dari Bookmarks. '
          'Tindakan ini tidak bisa dibatalkan.',
          style: TextStyle(fontSize: 13, color: AppColors.orange1),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: AppColors.purple3),
            ),
            child: const Text('Batal'),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.buttonGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Hapus'),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await _service.deletePost(post.id);
      if (!mounted) return;
      _toast('Postingan dihapus.');
      _refresh();
    } catch (e) {
      if (mounted) _toast('$e');
    }
  }

  Future<void> _openDetail(InspoPost post) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => InspoDetailScreen(postId: post.id)),
    );
    if (mounted) _refresh();
  }

  Widget _uploadButton(String label) {
    return ElevatedButton(
      onPressed: _upload,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.purple0,
        foregroundColor: AppColors.purple8,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }

  Widget _header(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Your ', style: Theme.of(context).textTheme.headlineMedium),
              OnfGradientText(
                'Post',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Spacer(),
              if (count > 0) _uploadButton('+ Upload'),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$count Postingan',
            style: const TextStyle(fontSize: 12, color: AppColors.orange1),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _panelColor,
              border: Border.all(color: AppColors.purple3),
            ),
            child: const Icon(Icons.image_outlined, color: AppColors.purple0),
          ),
          const SizedBox(height: 10),
          Text(
            'Belum ada postingan',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          const Text(
            'Bagikan outfit pertamamu ke komunitas OneNightFit',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.orange1),
          ),
          const SizedBox(height: 14),
          _uploadButton('Upload Outfit pertama kamu'),
        ],
      ),
    );
  }

  Widget _errorState(Object? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.orange1),
            ),
            const SizedBox(height: 16),
            OnfGradientButton(label: 'Retry', onPressed: _refresh),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Post')),
      body: !AuthService.isLoggedIn
          ? const Center(child: Text('Login dulu untuk melihat postinganmu.'))
          : FutureBuilder<List<InspoPost>>(
              future: _postsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.orange4),
                  );
                }

                if (snapshot.hasError) return _errorState(snapshot.error);

                final posts = snapshot.data ?? const <InspoPost>[];

                return RefreshIndicator(
                  color: AppColors.orange4,
                  onRefresh: _refresh,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: _header(posts.length)),
                      if (posts.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _emptyState(),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 280,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.62,
                                ),
                            delegate: SliverChildBuilderDelegate((context, i) {
                              final p = posts[i];
                              return MyPostCard(
                                key: ValueKey(p.id),
                                post: p,
                                onTap: () => _openDetail(p),
                                onEdit: () => _edit(p),
                                onDelete: () => _delete(p),
                              );
                            }, childCount: posts.length),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}