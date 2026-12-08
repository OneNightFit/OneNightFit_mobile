import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/services/inspo_services.dart';
import 'package:onenightfit_mobile/features/inspo/widgets/inspo_card.dart';
import 'package:onenightfit_mobile/screens/inspo_form.dart';
import 'package:onenightfit_mobile/widgets/gradient_button.dart';
import 'package:onenightfit_mobile/features/inspo/widgets/comment_sheet.dart';
import 'package:onenightfit_mobile/features/inspo/widgets/tagged_product_tile.dart';

class InspoDetailScreen extends StatefulWidget {
  final int postId;

  const InspoDetailScreen({super.key, required this.postId});

  @override
  State<InspoDetailScreen> createState() => _InspoDetailScreenState();
}

class _InspoDetailScreenState extends State<InspoDetailScreen> {
  final _service = InspoService();

  InspoPost? _post;
  Object? _error;
  List<InspoPost> _more = [];
  final List<Comment> _comments = dummyComments();

  bool _liked = false;
  int _likeCount = 0;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await _service.fetchPost(widget.postId);
      final all = await _service.fetchPosts();
      if (!mounted) return;
      setState(() {
        _post = p;
        _liked = p.liked;
        _likeCount = p.likeCount;
        _saved = p.saved;
        _more = all.where((e) => e.id != p.id).take(6).toList();
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  bool _requireLogin() {
    if (AuthService.isLoggedIn) return true;
    _toast('Kamu harus login dulu.');
    return false;
  }

  Future<void> _onLike() async {
    if (!_requireLogin()) return;
    final oldLiked = _liked, oldCount = _likeCount;
    setState(() {
      _liked = !_liked;
      _likeCount += _liked ? 1 : -1;
    });
    try {
      final res = await _service.toggleLike(widget.postId);
      if (!mounted) return;
      setState(() {
        _liked = res['liked'] as bool;
        _likeCount = res['count'] as int;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _liked = oldLiked;
        _likeCount = oldCount;
      });
      _toast('$e');
    }
  }

  Future<void> _onSave() async {
    if (!_requireLogin()) return;
    try {
      final saved = await _service.toggleBookmark(widget.postId);
      if (!mounted) return;
      setState(() => _saved = saved);
      _toast(saved ? 'Disimpan.' : 'Dihapus dari simpanan.');
    } catch (e) {
      _toast('$e');
    }
  }

  Future<void> _onEdit() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => InspoFormPage(post: _post)),
    );
    if (updated == true && mounted) {
      setState(() => _post = null);
      await _load();
      _toast('Postingan diperbarui.');
    }
  }

  Future<void> _onDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus postingan?'),
        content: const Text('Postingan yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await _service.deletePost(widget.postId);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _toast('$e');
    }
  }

  Future<void> _onShare() async {
    final p = _post!;
    await Clipboard.setData(ClipboardData(text: '${p.title}\n${p.imageUrl}'));
    _toast('Tautan disalin.');
  }

  Future<void> _onComment() async {
    await showCommentSheet(context, _comments);
    if (mounted) {
      setState(() {}); // refresh jumlah komentar
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _error != null
          ? Center(child: Text('$_error'))
          : _post == null
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(_post!),
    );
  }

  Widget _buildContent(InspoPost p) {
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
              const SizedBox(height: 8),

              Row(
                children: [
                  IconButton(
                    onPressed: _onLike,
                    icon: Icon(
                      _liked ? Icons.favorite : Icons.favorite_border,
                      color: _liked ? Colors.red : null,
                    ),
                  ),
                  Text('$_likeCount'),
                  IconButton(
                    onPressed: _onComment,
                    icon: const Icon(Icons.mode_comment_outlined),
                  ),
                  Text('${countComments(_comments)}'),
                  IconButton(
                    onPressed: _onShare,
                    icon: const Icon(Icons.share_outlined),
                  ),
                  const Spacer(),
                  if (p.isOwner) ...[
                    GradientButton(label: 'Edit', onPressed: _onEdit),
                    const SizedBox(width: 8),
                    GradientButton(label: 'Hapus', onPressed: _onDelete),
                  ] else
                    GradientButton(
                      label: _saved ? 'Saved' : 'Save',
                      onPressed: _onSave,
                    ),
                ],
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(Icons.person_outline, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      p.author,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (p.title.trim().isNotEmpty)
                Text(p.title, style: Theme.of(context).textTheme.headlineSmall),

              if (p.price != null) ...[
                const SizedBox(height: 4),
                Text(
                  '\$${p.price}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (p.caption.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(p.caption),
              ],
              if (p.categories.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: p.categories
                      .map((c) => Chip(label: Text(c)))
                      .toList(),
                ),
              ],

              if (p.products.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'Produk di outfit ini',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                for (final prod in p.products)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TaggedProductTile(product: prod),
                  ),
              ],

              if (_more.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'Explore More',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: _more.length,
                  itemBuilder: (context, i) {
                    final id = _more[i].id;
                    return GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => InspoDetailScreen(postId: id),
                          ),
                        );
                        if (mounted) _load();
                      },
                      child: InspoCard(post: _more[i]),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
