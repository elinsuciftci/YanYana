import 'package:flutter/material.dart';
import 'package:yanyana_p/core/services/backend_orchestrator.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/features/profile/profile_page.dart';
import 'package:yanyana_p/shared/models/dertlesme_post.dart';
import 'package:yanyana_p/shared/models/post_comment.dart';

/// Dertleşme gönderisinin detay sayfası — yorumlarla birlikte.
class DertlesmeDetailPage extends StatefulWidget {
  final DertlesmePost post;

  const DertlesmeDetailPage({super.key, required this.post});

  @override
  State<DertlesmeDetailPage> createState() => _DertlesmeDetailPageState();
}

class _DertlesmeDetailPageState extends State<DertlesmeDetailPage> {
  final _orchestrator = BackendOrchestrator.instance;
  final _commentCtrl = TextEditingController();
  bool _sending = false;

  static const _reactionEmojis = ['❤️', '🫂', '💪', '🙏', '😢'];

  Color get _categoryColor {
    switch (widget.post.category) {
      case 'Ağrı':
        return const Color(0xFFEF4444);
      case 'Yalnızlık':
        return const Color(0xFF8B5CF6);
      case 'Destek':
        return const Color(0xFF14B8A6);
      case 'Günlük':
        return const Color(0xFF60A5FA);
      case 'Teşekkür':
        return const Color(0xFFF472B6);
      default:
        return YanYanaColors.textMuted;
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;

    setState(() => _sending = true);
    try {
      await _orchestrator.addDertlesmeComment(
        postId: widget.post.id,
        text: text,
      );
      _commentCtrl.clear();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yorum gönderilemedi.')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return Scaffold(
      backgroundColor: YanYanaColors.background,
      appBar: AppBar(
        backgroundColor: YanYanaColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: YanYanaColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Dertleşme',
          style: TextStyle(
            color: YanYanaColors.textDark,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Gönderi detayı + yorumlar (scrollable)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Gönderi kartı ──────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: YanYanaColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: YanYanaColors.border),
                      boxShadow: YanYanaShadows.soft,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Yazar bilgisi
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: post.isAnonymous
                                    ? const Color(0xFFEDE9FE)
                                    : YanYanaColors.primaryLight,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Icon(
                                  post.isAnonymous
                                      ? Icons.visibility_off_rounded
                                      : Icons.person_rounded,
                                  color: post.isAnonymous
                                      ? YanYanaColors.accentPurple
                                      : YanYanaColors.primary,
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: post.isAnonymous
                                        ? null
                                        : () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => ProfilePage(
                                                  userId: post.authorId,
                                                  isReadOnly: true,
                                                ),
                                              ),
                                            );
                                          },
                                    child: Text(
                                      post.displayName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                        color: post.isAnonymous
                                            ? YanYanaColors.accentPurple
                                            : YanYanaColors.primary,
                                        decoration: post.isAnonymous
                                            ? null
                                            : TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _timeAgo(post.createdAt),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: YanYanaColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Kategori pill
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color:
                                    _categoryColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                post.category,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: _categoryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // İçerik
                        Text(
                          post.body,
                          style: const TextStyle(
                            fontSize: 16,
                            color: YanYanaColors.textDark,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Reaksiyonlar
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _reactionEmojis.map((emoji) {
                            final count = post.reactions[emoji] ?? 0;
                            return GestureDetector(
                              onTap: () => _orchestrator
                                  .addDertlesmeReaction(post.id, emoji),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: count > 0
                                      ? YanYanaColors.primaryLight
                                      : YanYanaColors.surfaceSoft,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: count > 0
                                        ? YanYanaColors.primary
                                            .withValues(alpha: 0.3)
                                        : YanYanaColors.border,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(emoji,
                                        style:
                                            const TextStyle(fontSize: 16)),
                                    if (count > 0) ...[
                                      const SizedBox(width: 4),
                                      Text(
                                        '$count',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: YanYanaColors.primary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Yorumlar başlığı ─────────────────────────
                  const Row(
                    children: [
                      Icon(Icons.forum_rounded,
                          color: YanYanaColors.accentPurple, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Yorumlar',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: YanYanaColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Yorum listesi (StreamBuilder) ────────────
                  StreamBuilder<List<PostComment>>(
                    stream:
                        _orchestrator.streamDertlesmeComments(post.id),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      final comments = snap.data ?? [];
                      if (comments.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: YanYanaColors.surfaceSoft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.chat_bubble_outline_rounded,
                                  color: YanYanaColors.textLight, size: 28),
                              SizedBox(height: 8),
                              Text(
                                'Henüz yorum yok',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: YanYanaColors.textMuted,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'İlk yorumu yap, destek ol!',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: YanYanaColors.textLight,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return Column(
                        children: comments
                            .map((c) => _CommentTile(comment: c))
                            .toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // ── Yorum yazma alanı (sabit alt bölge) ─────────────
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.of(context).padding.bottom + 12,
            ),
            decoration: BoxDecoration(
              color: YanYanaColors.surface,
              border: const Border(
                top: BorderSide(color: YanYanaColors.border),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentCtrl,
                    maxLines: 3,
                    minLines: 1,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Destek ol, yorum yaz...',
                      hintStyle:
                          const TextStyle(color: YanYanaColors.textLight),
                      filled: true,
                      fillColor: YanYanaColors.surfaceSoft,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: YanYanaColors.accentPurple,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: _sending ? null : _sendComment,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      child: _sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.send_rounded,
                              color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Az önce';
    if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
    if (diff.inHours < 24) return '${diff.inHours} saat önce';
    if (diff.inDays < 7) return '${diff.inDays} gün önce';
    return '${dt.day}.${dt.month}.${dt.year}';
  }
}

// ═══════════════════════════════════════════════════════════
// Yorum Kartı
// ═══════════════════════════════════════════════════════════
class _CommentTile extends StatelessWidget {
  final PostComment comment;

  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: YanYanaColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: YanYanaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: YanYanaColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(Icons.person_rounded,
                      color: YanYanaColors.primary, size: 18),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfilePage(
                          userId: comment.authorId,
                          isReadOnly: true,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    comment.authorName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: YanYanaColors.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              Text(
                _timeAgo(comment.createdAt),
                style: const TextStyle(
                  fontSize: 11,
                  color: YanYanaColors.textLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            comment.text,
            style: const TextStyle(
              fontSize: 14,
              color: YanYanaColors.textDark,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Az önce';
    if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
    if (diff.inHours < 24) return '${diff.inHours} saat önce';
    if (diff.inDays < 7) return '${diff.inDays} gün önce';
    return '${dt.day}.${dt.month}.${dt.year}';
  }
}
