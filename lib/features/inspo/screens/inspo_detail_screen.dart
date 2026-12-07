import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/services/inspo_services.dart';

class InspoDetailScreen extends StatefulWidget {
  final int postId;

  const InspoDetailScreen({super.key, required this.postId});

  @override
  State<InspoDetailScreen> createState() => _InspoDetailScreenState();
}

class _InspoDetailScreenState extends State<InspoDetailScreen> {
  late Future<InspoPost> _future;

  @override
  void initState() {
    super.initState();
    _future = InspoService().fetchPost(widget.postId);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Inspo',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<InspoPost>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('${snapshot.error}', textAlign: TextAlign.center),
              ),
            );
          }

          final p = snapshot.data!;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Gambar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        p.imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => const SizedBox(
                          height: 240,
                          child: Center(
                            child: Icon(Icons.broken_image_outlined, size: 48),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Judul
                    Text(
                      p.title.isEmpty ? '(Tanpa judul)' : p.title,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),

                    // Author dn like
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 16),
                        const SizedBox(width: 4),
                        Expanded(child: Text(p.author)),
                        Icon(
                          p.liked ? Icons.favorite : Icons.favorite_border,
                          color: Colors.red,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text('${p.likeCount}'),
                      ],
                    ),

                    // Harga
                    if (p.price != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        '\$${p.price}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ],

                    // Capt
                    if (p.caption.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(p.caption),
                    ],

                    // Kategori
                    if (p.categories.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: p.categories.map((c) => Chip(label: Text(c))).toList(),
                      ),
                    ],

                    // Hashtags
                    if (p.hashtags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: p.hashtags
                            .map(
                              (t) => Text(
                                '#$t',
                                style: TextStyle(color: colors.secondary),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}