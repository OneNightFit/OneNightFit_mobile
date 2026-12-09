import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';

class Comment {
  Comment({
    required this.author,
    required this.text,
    required this.time,
    this.likes = 0,
    this.liked = false,
    List<Comment>? replies,
  }) : replies = replies ?? [];

  final String author;
  final String text;
  final String time;
  int likes;
  bool liked;
  final List<Comment> replies;
}

/// Data dummy
List<Comment> dummyComments() => [
  Comment(
    author: 'Fahira',
    text: 'Outfit-nya cakep banget, ini ukuran apa ya?',
    time: '2 jam lalu',
    likes: 3,
    replies: [
      Comment(
        author: 'Kayla',
        text: 'Ukuran M kak, muat banget!',
        time: '45 menit lalu',
        likes: 1,
      ),
    ],
  ),
  Comment(
    author: 'Alifah',
    text: 'Cocok dipakai buat acara kampus nih.',
    time: '1 hari lalu',
  ),
];

int countComments(List<Comment> list) =>
    list.fold(0, (sum, c) => sum + 1 + c.replies.length);

Future<void> showCommentSheet(BuildContext context, List<Comment> comments) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.primary900,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _CommentSheet(comments: comments),
  );
}

class _CommentSheet extends StatefulWidget {
  const _CommentSheet({required this.comments});

  final List<Comment> comments;

  @override
  State<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheet> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Comment? _replyTo;

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _toggleLike(Comment c) {
    setState(() {
      c.liked = !c.liked;
      c.likes += c.liked ? 1 : -1;
    });
  }

  void _startReply(Comment c) {
    setState(() => _replyTo = c);
    _focus.requestFocus();
  }

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      final c = Comment(author: 'Kamu', text: text, time: 'Baru saja');
      final target = _replyTo;
      if (target != null) {
        target.replies.add(c);
      } else {
        widget.comments.insert(0, c);
      }
      _replyTo = null;
      _ctrl.clear();
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final height = MediaQuery.of(context).size.height * 0.75;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.neutral400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Komentar (${countComments(widget.comments)})',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: widget.comments.isEmpty
                  ? const Center(
                      child: Text('Belum ada komentar. Jadi yang pertama!'),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: widget.comments.length,
                      separatorBuilder: (context, i) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, i) {
                        final c = widget.comments[i];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _CommentTile(
                              comment: c,
                              onLike: () => _toggleLike(c),
                              onReply: () => _startReply(c),
                            ),
                            for (final r in c.replies)
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 44,
                                  top: 12,
                                ),
                                child: _CommentTile(
                                  comment: r,
                                  isReply: true,
                                  onLike: () => _toggleLike(r),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
            ),
            if (_replyTo != null)
              Container(
                width: double.infinity,
                color: AppColors.primary800,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Membalas ${_replyTo!.author}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _replyTo = null),
                      child: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        focusNode: _focus,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        style: const TextStyle(color: AppColors.primary800),
                        decoration: InputDecoration(
                          hintText: 'Share your thoughts',
                          hintStyle: const TextStyle(color: AppColors.neutral400),
                          filled: true,
                          fillColor: AppColors.secondary0,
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
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Kirim',
                      onPressed: _send,
                      icon: const Icon(Icons.send, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.secondary400,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.onLike,
    this.onReply,
    this.isReply = false,
  });

  final Comment comment;
  final VoidCallback onLike;
  final VoidCallback? onReply;
  final bool isReply;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: isReply ? 14 : 18,
          backgroundColor: AppColors.primary600,
          child: Text(
            comment.author.isEmpty ? '?' : comment.author[0].toUpperCase(),
            style: TextStyle(
              fontSize: isReply ? 12 : 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      comment.author,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    comment.time,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.neutral400,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(comment.text),
              const SizedBox(height: 4),
              Wrap(
                spacing: 16,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _Action(label: 'Suka', active: comment.liked, onTap: onLike),
                  if (onReply != null) _Action(label: 'Balas', onTap: onReply!),
                  if (comment.likes > 0)
                    Text(
                      'Disukai ${comment.likes} orang',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.neutral400,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? AppColors.primary0 : AppColors.secondary100,
          ),
        ),
      ),
    );
  }
}
