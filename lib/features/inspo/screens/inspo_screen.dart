import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/screens/inspo_detail_screen.dart';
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
    setState(() => _future = _service.fetchPosts(q: _searchCtrl.text));
    await _future;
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
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (context) => const InspoFormPage()),
          );
          if (added == true) _refresh();
        },
        icon: const Icon(Icons.add),
        label: const Text('Upload'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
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
                  icon: const Icon(Icons.search, color: AppColors.purple8),
                  onPressed: _refresh,
                ),
              ),
            ),
          ),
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
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${snapshot.error}', textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _refresh,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  );
                }
                final posts = snapshot.data ?? [];
                if (posts.isEmpty) {
                  return const Center(child: Text('Tidak ada inspo ditemukan.'));
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: posts.length,
                    itemBuilder: (context, i) => GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                InspoDetailScreen(postId: posts[i].id),
                          ),
                        );
                        if (mounted) _refresh();
                      },
                      child: InspoCard(post: posts[i]),
                    ),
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