import 'dart:async';

import 'package:flutter/material.dart';
import 'package:yanyana_p/core/services/backend_orchestrator.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/features/dertlesme/dertlesme_detail_page.dart';
import 'package:yanyana_p/features/profile/profile_page.dart';
import 'package:yanyana_p/shared/models/dertlesme_post.dart';

class DertlesmePage extends StatefulWidget {
  const DertlesmePage({super.key});

  @override
  State<DertlesmePage> createState() => _DertlesmePageState();
}

class _DertlesmePageState extends State<DertlesmePage> {
  final _orchestrator = BackendOrchestrator.instance;

  List<DertlesmePost> _posts = const [];
  bool _loading = true;
  String _selectedCategory = 'Tümü';
  StreamSubscription<List<DertlesmePost>>? _sub;

  static const _categories = [
    'Tümü',
    'Ağrı',
    'Yalnızlık',
    'Destek',
    'Günlük',
    'Teşekkür',
  ];

  static const _categoryIcons = {
    'Tümü': Icons.all_inclusive_rounded,
    'Ağrı': Icons.healing_rounded,
    'Yalnızlık': Icons.sentiment_dissatisfied_rounded,
    'Destek': Icons.support_rounded,
    'Günlük': Icons.edit_note_rounded,
    'Teşekkür': Icons.favorite_rounded,
  };

  static const _categoryColors = {
    'Ağrı': Color(0xFFEF4444),
    'Yalnızlık': Color(0xFF8B5CF6),
    'Destek': Color(0xFF14B8A6),
    'Günlük': Color(0xFF60A5FA),
    'Teşekkür': Color(0xFFF472B6),
  };

  @override
  void initState() {
    super.initState();
    _sub = _orchestrator.streamDertlesmePosts().listen(
      (posts) {
        if (!mounted) return;
        setState(() {
          _posts = posts;
          _loading = false;
        });
      },
      onError: (_) {
        if (!mounted) return;
        setState(() => _loading = false);
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  List<DertlesmePost> get _filteredPosts {
    if (_selectedCategory == 'Tümü') return _posts;
    return _posts.where((p) => p.category == _selectedCategory).toList();
  }

  // ── Yeni dert paylaş ──────────────────────────────────────
  Future<void> _showCreateSheet() async {
    final bodyCtrl = TextEditingController();
    String category = 'Günlük';
    bool isAnonymous = false;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: YanYanaColors.surface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: YanYanaShadows.card,
                ),
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 48,
                        height: 5,
                        decoration: BoxDecoration(
                          color: YanYanaColors.border,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Derdini Paylaş',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: YanYanaColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Burada güvendesin. Derdini yaz, topluluk seninle.',
                      style: TextStyle(
                        fontSize: 13,
                        color: YanYanaColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Anonim toggle
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isAnonymous
                            ? const Color(0xFFEDE9FE)
                            : YanYanaColors.surfaceSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isAnonymous
                              ? YanYanaColors.accentPurple
                              : YanYanaColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isAnonymous
                                ? Icons.visibility_off_rounded
                                : Icons.person_rounded,
                            color: isAnonymous
                                ? YanYanaColors.accentPurple
                                : YanYanaColors.textMuted,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isAnonymous
                                  ? 'Anonim olarak paylaş'
                                  : 'İsminle paylaş',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: isAnonymous
                                    ? YanYanaColors.accentPurple
                                    : YanYanaColors.textDark,
                              ),
                            ),
                          ),
                          Switch(
                            value: isAnonymous,
                            activeColor: YanYanaColors.accentPurple,
                            onChanged: (v) =>
                                setSheetState(() => isAnonymous = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Kategori seçimi
                    const Text(
                      'Kategori',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: YanYanaColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories
                          .where((c) => c != 'Tümü')
                          .map((c) {
                        final selected = category == c;
                        final color =
                            _categoryColors[c] ?? YanYanaColors.primary;
                        return GestureDetector(
                          onTap: () => setSheetState(() => category = c),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? color
                                  : YanYanaColors.surfaceSoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? Colors.transparent
                                    : YanYanaColors.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _categoryIcons[c] ?? Icons.tag_rounded,
                                  size: 16,
                                  color: selected
                                      ? Colors.white
                                      : YanYanaColors.textMuted,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  c,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : YanYanaColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // Dert metni
                    TextFormField(
                      controller: bodyCtrl,
                      maxLines: 5,
                      minLines: 3,
                      style: const TextStyle(
                        fontSize: 15,
                        color: YanYanaColors.textDark,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Neler hissediyorsun? Paylaş...',
                        hintStyle: const TextStyle(
                          color: YanYanaColors.textLight,
                        ),
                        filled: true,
                        fillColor: YanYanaColors.surfaceSoft,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: YanYanaColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: YanYanaColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: YanYanaColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Paylaş butonu
                    SizedBox(
                      width: double.infinity,
                      child: GradientButton(
                        label: 'Paylaş',
                        icon: Icons.send_rounded,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
                        ),
                        onPressed: () {
                          if (bodyCtrl.text.trim().isEmpty) return;
                          Navigator.pop(ctx, true);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (ok != true) {
      bodyCtrl.dispose();
      return;
    }

    try {
      final earnedBadge = await _orchestrator.addDertlesmePost(
        body: bodyCtrl.text.trim(),
        category: category,
        isAnonymous: isAnonymous,
      );
      if (!mounted) return;
      if (earnedBadge) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('🎉 Tebrikler!'),
            content: const Text(
              'İlk derdini paylaştığın için "Dertleşen" rozeti kazandın!\nProfilinden rozetini görüntüleyebilirsin.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Harika'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Derdin paylaşıldı 💭')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Gönderi paylaşılamadı. Lütfen tekrar deneyin.')),
      );
    } finally {
      bodyCtrl.dispose();
    }
  }

  // ── Reaksiyon ekleme ──────────────────────────────────────
  void _addReaction(DertlesmePost post, String emoji) {
    _orchestrator.addDertlesmeReaction(post.id, emoji);
  }

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPosts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Başlık
        Row(
          children: [
            const Icon(Icons.chat_bubble_rounded,
                color: YanYanaColors.accentPurple, size: 24),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Dertleşme Duvarı',
                style: TextStyle(
                  color: YanYanaColors.textDark,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: _showCreateSheet,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Dertleş',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              style: FilledButton.styleFrom(
                backgroundColor: YanYanaColors.accentPurple,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Kategori filtreleri
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = _categories[i];
              final selected = _selectedCategory == cat;
              final color =
                  _categoryColors[cat] ?? YanYanaColors.accentPurple;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? color : YanYanaColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? Colors.transparent : YanYanaColors.border,
                    ),
                    boxShadow: selected ? YanYanaShadows.soft : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _categoryIcons[cat] ?? Icons.tag_rounded,
                        size: 16,
                        color: selected ? Colors.white : YanYanaColors.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        cat,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : YanYanaColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // İçerik
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (filtered.isEmpty)
          _buildEmptyState()
        else
          ...filtered.map((post) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _DertPostCard(
                  post: post,
                  onReaction: (emoji) => _addReaction(post, emoji),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DertlesmeDetailPage(post: post),
                    ),
                  ),
                ),
              )),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: YanYanaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: YanYanaColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded,
                color: YanYanaColors.accentPurple, size: 32),
          ),
          const SizedBox(height: 14),
          const Text(
            'Henüz dert paylaşılmadı',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: YanYanaColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'İlk derdini paylaşarak topluluğa cesaret ver.\nAnonim de yazabilirsin.',
            textAlign: TextAlign.center,
            style: TextStyle(color: YanYanaColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// Dert Gönderi Kartı
// ═══════════════════════════════════════════════════════════
class _DertPostCard extends StatelessWidget {
  final DertlesmePost post;
  final ValueChanged<String> onReaction;
  final VoidCallback onTap;

  const _DertPostCard({
    required this.post,
    required this.onReaction,
    required this.onTap,
  });

  static const _reactionEmojis = ['❤️', '🫂', '💪', '🙏', '😢'];

  Color get _categoryColor {
    switch (post.category) {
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
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: YanYanaColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: YanYanaColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Üst: yazar + kategori + zaman
            Row(
              children: [
                // Avatar
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: post.isAnonymous
                        ? const Color(0xFFEDE9FE)
                        : YanYanaColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      post.isAnonymous
                          ? Icons.visibility_off_rounded
                          : Icons.person_rounded,
                      color: post.isAnonymous
                          ? YanYanaColors.accentPurple
                          : YanYanaColors.primary,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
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
                            fontSize: 14,
                            color: post.isAnonymous
                                ? YanYanaColors.accentPurple
                                : YanYanaColors.primary,
                            decoration: post.isAnonymous
                                ? null
                                : TextDecoration.underline,
                          ),
                        ),
                      ),
                      Text(
                        _timeAgo(post.createdAt),
                        style: const TextStyle(
                          fontSize: 11,
                          color: YanYanaColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
                // Kategori pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _categoryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    post.category,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _categoryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // İçerik
            Text(
              post.body,
              style: const TextStyle(
                fontSize: 15,
                color: YanYanaColors.textDark,
                height: 1.5,
              ),
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 14),

            // Reaksiyonlar + yorum butonu
            Row(
              children: [
                // Emoji reactions
                ..._reactionEmojis.map((emoji) {
                  final count = post.reactions[emoji] ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: GestureDetector(
                      onTap: () => onReaction(emoji),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: count > 0
                              ? YanYanaColors.primaryLight
                              : YanYanaColors.surfaceSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: count > 0
                                ? YanYanaColors.primary.withValues(alpha: 0.3)
                                : YanYanaColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(emoji, style: const TextStyle(fontSize: 14)),
                            if (count > 0) ...[
                              const SizedBox(width: 3),
                              Text(
                                '$count',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: YanYanaColors.primary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const Spacer(),
                // Yorum butonu
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: YanYanaColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: YanYanaColors.border),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded,
                          size: 15, color: YanYanaColors.textMuted),
                      SizedBox(width: 4),
                      Text(
                        'Yorum',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: YanYanaColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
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
