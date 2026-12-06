import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/services/inspo_services.dart';
import 'package:onenightfit_mobile/features/inspo/widgets/inspo_card.dart';
import 'package:onenightfit_mobile/screens/inspo_form.dart';
import 'package:onenightfit_mobile/widgets/left_drawer.dart';
import 'package:onenightfit_mobile/features/inspo/screens/inspo_detail_screen.dart';

class InspoScreen extends StatefulWidget {
  const InspoScreen({super.key});

  @override
  State<InspoScreen> createState() => _InspoScreenState();
}

class _InspoScreenState extends State<InspoScreen> {
  final _service = InspoService();
  late Future<List<InspoPost>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchPosts();
  }

  Future<void> _refresh() async {
    setState(() => _future = _service.fetchPosts());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Inspo',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.primary,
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
        icon:const Icon(Icons.add),
        label: const Text('Upload'),
      ),
      body: FutureBuilder<List<InspoPost>>(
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
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }
          final posts = snapshot.data ?? [];
          if (posts.isEmpty) {
            return const Center(child: Text('Belum ada inspo.'));
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.75,
              ),
              itemCount: posts.length,
              itemBuilder: (context, i) => GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => InspoDetailScreen(postId: posts[i].id),
                  ),
                ),
                child: InspoCard(post: posts[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}
