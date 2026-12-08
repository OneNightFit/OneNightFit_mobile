import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/screens/inspo_detail_screen.dart';
import 'package:onenightfit_mobile/features/inspo/screens/bookmarks_screen.dart';
import 'package:onenightfit_mobile/features/inspo/services/inspo_services.dart';
import 'package:onenightfit_mobile/features/inspo/widgets/inspo_card.dart';
import 'package:onenightfit_mobile/screens/inspo_form.dart';
import 'package:onenightfit_mobile/widgets/left_drawer.dart';

class InspoScreen extends StatefulWidget {
  const InspoScreen({super.key});

  @override
  State<InspoScreen> createState() => _InspoScreenState();
}

class _InspoScreenState extends State<InspoScreen> {
  final _service = InspoService();
  final _searchCtrl = TextEditingController();

  late Future<List<InspoPost>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchPosts();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _service.fetchPosts(q: _searchCtrl.text);
    });

    await _future;
  }

  Future<void> _openBookmarks() async {
    if (!AuthService.isLoggedIn) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Kamu harus login dulu.')));
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BookmarksScreen()),
    );
  }

  Future<void> _openInspoForm() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const InspoFormPage()),
    );

    if (!mounted) return;

    if (added == true) {
      await _refresh();
    }
  }

  Future<void> _openPostDetail(int postId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InspoDetailScreen(postId: postId),
      ),
    );

    if (!mounted) return;

    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspo'),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      drawer: const LeftDrawer(),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openInspoForm,
        icon: const Icon(Icons.add),
        label: const Text('Upload'),
      ),

      body: Column(
        children: [
          // Search bar dan bookmarks
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _refresh(),
                    style: const TextStyle(color: AppColors.purple8),
                    decoration: InputDecoration(
                      hintText: 'Search styles, brands...',
                      hintStyle: const TextStyle(color: AppColors.gray4),
                      filled: true,
                      fillColor: AppColors.orange0,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.search,
                          color: AppColors.purple8,
                        ),
                        onPressed: _refresh,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                IconButton.outlined(
                  tooltip: 'Bookmarks',
                  icon: const Icon(Icons.bookmark_border),
                  style: IconButton.styleFrom(
                    foregroundColor: AppColors.orange0,
                    side: const BorderSide(color: AppColors.orange0),
                  ),
                  onPressed: _openBookmarks,
                ),
              ],
            ),
          ),

          // Daftar inspo posts
          Expanded(
            child: FutureBuilder<List<InspoPost>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Failed to load posts.'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _refresh,
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  );
                }

                final posts = snapshot.data ?? [];

                if (posts.isEmpty) {
                  return const Center(child: Text('No posts found.'));
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.65,
                        ),
                    itemCount: posts.length,
                    itemBuilder: (context, i) {
                      return GestureDetector(
                        onTap: () => _openPostDetail(posts[i].id),
                        child: InspoCard(post: posts[i]),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
