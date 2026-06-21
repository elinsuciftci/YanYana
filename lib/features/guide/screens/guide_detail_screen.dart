import 'package:flutter/material.dart';
import 'package:yanyana_p/core/constants/role_constants.dart';
import 'package:yanyana_p/core/services/accessibility_service.dart';
import 'package:yanyana_p/core/services/auth_service.dart';
import 'package:yanyana_p/core/services/guide_service.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/shared/widgets/accessibility_widgets.dart';
import 'package:yanyana_p/features/profile/profile_page.dart';
import '../models/guide_model.dart';

class GuideDetailScreen extends StatefulWidget {
  final Guide guide;
  const GuideDetailScreen({super.key, required this.guide});

  @override
  State<GuideDetailScreen> createState() => _GuideDetailScreenState();
}

class _GuideDetailScreenState extends State<GuideDetailScreen>
    with SingleTickerProviderStateMixin {
  late String _userId;
  late bool _isStaff;
  late bool _isVolunteer;   // userType == volunteer (admin onaylı)
  late bool _isDisabledUser;

  bool _isApproving = false;
  bool _isLiking = false;

  // Firestore'dan gelen ilerleme
  Map<String, bool> _stepProgress = {};
  bool _isGuideCompleted = false;
  bool _hasUserLiked = false;
  int _currentLikes = 0;

  // Tamamlanma animasyonu kontrolü
  late AnimationController _celebrationController;
  late Animation<double> _celebrationAnim;
  bool _showCelebration = false;

  @override
  void initState() {
    super.initState();
    final user = AuthService.instance.currentUser;
    _userId = user?.id ?? '';
    _isStaff     = user?.isStaff ?? false;
    _isVolunteer = user?.userType == AppUserType.volunteer;
    _isDisabledUser = user?.userType == AppUserType.disabledUser;
    _currentLikes = widget.guide.likes;

    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _celebrationAnim = CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    AccessibilityService.instance.stop();
    _celebrationController.dispose();
    super.dispose();
  }

  // ─── Beğeni (toggle, 1 kullanıcı 1 beğeni) ───────────────────────────────

  Future<void> _toggleLike() async {
    if (_isLiking || _userId.isEmpty) return;
    setState(() => _isLiking = true);
    try {
      final nowLiked = await GuideService.instance.toggleLike(
        widget.guide.id,
        _userId,
      );
      if (mounted) {
        setState(() {
          _hasUserLiked = nowLiked;
          _currentLikes += nowLiked ? 1 : -1;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Beğeni hatası: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLiking = false);
    }
  }

  // ─── Adım ilerleme ────────────────────────────────────────────────────────

  Future<void> _toggleStep(GuideStep step) async {
    if (_userId.isEmpty) return;
    final newVal = !(_stepProgress[step.id] ?? false);
    setState(() => _stepProgress[step.id] = newVal);

    try {
      await GuideService.instance.saveStepProgress(
        userId: _userId,
        guideId: widget.guide.id,
        stepId: step.id,
        isCompleted: newVal,
        totalSteps: widget.guide.steps.length,
      );
    } catch (e) {
      // Geri al
      if (mounted) setState(() => _stepProgress[step.id] = !newVal);
    }
  }

  int get _completedCount =>
      _stepProgress.values.where((v) => v == true).length;

  double get _progressPct {
    if (widget.guide.steps.isEmpty) return 0.0;
    return _completedCount / widget.guide.steps.length;
  }

  // ─── Moderasyon ──────────────────────────────────────────────────────────

  Future<void> _approveGuide() async {
    setState(() => _isApproving = true);
    try {
      await GuideService.instance.approveGuide(widget.guide.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Rehber onaylandı ve yayına alındı!')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    } finally {
      if (mounted) setState(() => _isApproving = false);
    }
  }

  Future<void> _rejectGuide() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rehberi Reddet'),
        content: const Text('Bu rehber silinecek. Emin misiniz?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('İptal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reddet',
                style: TextStyle(color: YanYanaColors.sos)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await GuideService.instance.rejectGuide(widget.guide.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Rehber reddedildi ve silindi.')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  // ─── TTS metinleri ───────────────────────────────────────────────────────

  List<String> get _fullPageTexts {
    final texts = <String>[
      widget.guide.title,
      widget.guide.description,
      '${widget.guide.steps.length} adım var.',
    ];
    for (var i = 0; i < widget.guide.steps.length; i++) {
      final s = widget.guide.steps[i];
      texts.add('Adım ${i + 1}: ${s.title}. ${s.description}');
    }
    return texts;
  }

  // ─── Tamamlanma kutlaması ─────────────────────────────────────────────────

  void _triggerCelebration() {
    if (_showCelebration) return;
    setState(() => _showCelebration = true);
    _celebrationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    if (_userId.isEmpty) {
      return _buildScaffold(
        child: const Center(child: Text('Giriş yapmanız gerekiyor.')),
      );
    }

    // İki stream paralel dinlenir: progress + like durumu
    return StreamBuilder<Map<String, dynamic>>(
      stream: GuideService.instance
          .streamUserProgress(_userId, widget.guide.id),
      builder: (context, progressSnap) {
        if (progressSnap.hasData) {
          final data = progressSnap.data!;
          final rawSteps = (data['steps'] as Map<String, dynamic>?) ?? {};
          _stepProgress = rawSteps
              .map((k, v) => MapEntry(k, v == true));
          final wasCompleted = _isGuideCompleted;
          _isGuideCompleted = data['isCompleted'] == true;
          if (_isGuideCompleted && !wasCompleted) {
            // Yeni tamamlandı → kutlama
            WidgetsBinding.instance
                .addPostFrameCallback((_) => _triggerCelebration());
          }
        }

        return StreamBuilder<bool>(
          stream: GuideService.instance
              .streamHasUserLiked(widget.guide.id, _userId),
          builder: (context, likeSnap) {
            if (likeSnap.hasData) {
              _hasUserLiked = likeSnap.data!;
            }

            return StreamBuilder<Guide?>(
              stream:
                  GuideService.instance.streamGuide(widget.guide.id),
              builder: (context, guideSnap) {
                final guide = guideSnap.data ?? widget.guide;
                _currentLikes = guide.likes;

                return _buildScaffold(
                  guide: guide,
                  child: _buildBody(guide),
                );
              },
            );
          },
        );
      },
    );
  }

  Scaffold _buildScaffold({Guide? guide, required Widget child}) {
    return Scaffold(
      backgroundColor: YanYanaColors.background,
      appBar: AppBar(
        backgroundColor: YanYanaColors.surface,
        title: Text(guide?.title ?? widget.guide.title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: YanYanaColors.textDark,
                fontSize: 18)),
        iconTheme: const IconThemeData(color: YanYanaColors.textDark),
        elevation: 0,
        actions: [
          TtsReadButton(
            texts: _fullPageTexts,
            tooltip: 'Rehberi Sesli Oku',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: child,
    );
  }

  Widget _buildBody(Guide guide) {
    return Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kapak görseli
              if (guide.coverImageUrl != null)
                Image.network(
                  guide.coverImageUrl!,
                  height: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _placeholderHeader(),
                )
              else
                _placeholderHeader(),

              // Tamamlanma banner (yeşil)
              if (_isGuideCompleted) _buildCompletedBanner(),

              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Moderasyon Bandı:
                    //   Staff veya Volunteer → Onayla + Reddet butonları (kendi içerikleri hariç)
                    //   Kendi rehberini gönderen kişi → Bekleme mesajı
                    if (!guide.isApproved &&
                        (_isStaff || _isVolunteer || guide.authorId == _userId))
                      _buildModerationPanel(guide),

                    // Yazar
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfilePage(
                              userId: guide.authorId, isReadOnly: true),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person_outline,
                              size: 16, color: YanYanaColors.textLight),
                          const SizedBox(width: 4),
                          Text(
                            '${guide.authorName} · ${guide.authorRole}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: YanYanaColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: YanYanaColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    Text(guide.title,
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: YanYanaColors.textDark)),
                    const SizedBox(height: 12),
                    Text(guide.description,
                        style: const TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: YanYanaColors.textMuted)),

                    const SizedBox(height: 24),

                    // İlerleme barı
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: _progressPct,
                              minHeight: 12,
                              backgroundColor: YanYanaColors.surfaceSoft,
                              color: _isGuideCompleted
                                  ? YanYanaColors.success
                                  : YanYanaColors.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$_completedCount / ${guide.steps.length} Adım Tamamlandı',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: _isGuideCompleted
                                        ? YanYanaColors.success
                                        : YanYanaColors.primary,
                                    fontSize: 14),
                              ),
                              if (_isGuideCompleted)
                                const Row(
                                  children: [
                                    Icon(Icons.check_circle_rounded,
                                        color: YanYanaColors.success, size: 18),
                                    SizedBox(width: 4),
                                    Text('Tamamlandı!',
                                        style: TextStyle(
                                            color: YanYanaColors.success,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13)),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Sesli oku (engelli)
                    if (_isDisabledUser) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          final stepTexts = guide.steps
                              .asMap()
                              .entries
                              .map((e) =>
                                  'Adım ${e.key + 1}: ${e.value.title}. ${e.value.description}')
                              .toList();
                          AccessibilityService.instance.speakAll(stepTexts);
                        },
                        icon: const Icon(Icons.record_voice_over_rounded,
                            color: YanYanaColors.accentBlue),
                        label: const Text('Tüm Adımları Sesli Oku',
                            style:
                                TextStyle(color: YanYanaColors.accentBlue)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: YanYanaColors.accentBlue),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
                    const Text('Adımlar',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: YanYanaColors.textDark)),
                    const SizedBox(height: 16),

                    ...guide.steps.asMap().entries.map(
                          (entry) =>
                              _buildStepCard(entry.value, entry.key + 1),
                        ),

                    const SizedBox(height: 32),

                    // Beğeni bölümü
                    _buildLikeSection(),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Tamamlanma kutlama animasyonu
        if (_showCelebration)
          Positioned.fill(
            child: IgnorePointer(
              child: ScaleTransition(
                scale: _celebrationAnim,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 32),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: YanYanaColors.success.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: YanYanaColors.success.withValues(alpha: 0.4),
                          blurRadius: 40,
                          spreadRadius: 4,
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🎉', style: TextStyle(fontSize: 64)),
                        const SizedBox(height: 16),
                        const Text(
                          'Tebrikler!',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Rehberi başarıyla tamamladın!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white70, fontSize: 16),
                        ),
                        const SizedBox(height: 24),
                        TextButton(
                          onPressed: () {
                            _celebrationController.reverse().then((_) {
                              if (mounted) {
                                setState(() => _showCelebration = false);
                              }
                            });
                          },
                          child: const Text('Harika!',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ─── Alt Widgetler ─────────────────────────────────────────────────────────

  Widget _buildCompletedBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [YanYanaColors.success, Color(0xFF16A34A)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: YanYanaColors.success.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(Icons.emoji_events_rounded, color: Colors.white, size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rehberi Tamamladın! 🏆',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16)),
                Text('Tüm adımları başarıyla bitirdin.',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModerationPanel(Guide guide) {
    // Volunteer veya staff kendi OLMAYAN bir rehberi onaylayabilir/reddedebilir.
    final canApprove = (_isStaff || _isVolunteer) && guide.authorId != _userId;
    // İçeriği Gönderen kullanıcı ise sadece bekleme mesajı görür.
    final isOwnGuide = guide.authorId == _userId;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: YanYanaColors.warning.withValues(alpha: 0.1),
        border: Border.all(color: YanYanaColors.warning, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: YanYanaColors.warning, size: 24),
              SizedBox(width: 8),
              Text('Moderasyon Bekliyor',
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: YanYanaColors.warning)),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Bu içerik henüz yayında değil.',
              style: TextStyle(fontSize: 13, color: YanYanaColors.textDark)),

          // ─ Onayla / Reddet: Gönüllü veya Staff, kendi içeriği DEĞİL ise ─
          if (canApprove) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _isApproving
                      ? const Center(child: CircularProgressIndicator())
                      : GradientButton(
                          height: 48,
                          label: 'Onayla',
                          icon: Icons.check_rounded,
                          gradient: const LinearGradient(colors: [
                            YanYanaColors.success,
                            Color(0xFF16A34A),
                          ]),
                          onPressed: _approveGuide,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GradientButton(
                    height: 48,
                    label: 'Reddet',
                    icon: Icons.close_rounded,
                    gradient: const LinearGradient(colors: [
                      YanYanaColors.sos,
                      Colors.redAccent,
                    ]),
                    onPressed: _rejectGuide,
                  ),
                ),
              ],
            ),
          ],

          // ─ Kendi rehberi: sadece bekleme bilgisi ─
          if (isOwnGuide) ...[
            const SizedBox(height: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: YanYanaColors.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.hourglass_top_rounded,
                      color: YanYanaColors.warning, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Rehberiniz onay bekliyor. Başka bir gönüllü veya yönetici onaylayacak.',
                      style: TextStyle(
                          color: YanYanaColors.warning,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLikeSection() {
    return Center(
      child: Column(
        children: [
          const Text(
            'Bu rehber sana yardımcı oldu mu?',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: YanYanaColors.textDark),
          ),
          const SizedBox(height: 16),
          _isLiking
              ? const SizedBox(
                  height: 52,
                  child: Center(child: CircularProgressIndicator()))
              : GestureDetector(
                  onTap: _toggleLike,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: _hasUserLiked
                          ? const LinearGradient(colors: [
                              YanYanaColors.success,
                              Color(0xFF16A34A),
                            ])
                          : supportGradient,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: (_hasUserLiked
                                  ? YanYanaColors.success
                                  : YanYanaColors.primary)
                              .withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _hasUserLiked
                              ? Icons.thumb_up_alt_rounded
                              : Icons.thumb_up_alt_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _hasUserLiked
                              ? 'Beğendin! ($_currentLikes)'
                              : 'Evet, faydalı! ($_currentLikes)',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
          if (_hasUserLiked)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Tekrar basarak beğeniyi geri alabilirsin.',
                style: TextStyle(
                    color: YanYanaColors.textMuted, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _placeholderHeader() {
    return Container(
      height: 200,
      color: YanYanaColors.primaryLight,
      child: const Icon(Icons.menu_book, size: 80, color: YanYanaColors.primary),
    );
  }

  Widget _buildStepCard(GuideStep step, int stepNumber) {
    final isCompleted = _stepProgress[step.id] ?? false;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isCompleted
            ? YanYanaColors.success.withValues(alpha: 0.05)
            : YanYanaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: isCompleted
            ? Border.all(
                color: YanYanaColors.success.withValues(alpha: 0.6), width: 2)
            : Border.all(color: Colors.transparent, width: 2),
        boxShadow: isCompleted ? [] : YanYanaShadows.soft,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? YanYanaColors.success
                        : YanYanaColors.primaryLight,
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 22)
                        : Text(
                            stepNumber.toString(),
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: YanYanaColors.primary),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      decoration:
                          isCompleted ? TextDecoration.lineThrough : null,
                      color: isCompleted
                          ? YanYanaColors.textLight
                          : YanYanaColors.textDark,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up, size: 28),
                  color: YanYanaColors.accentBlue,
                  tooltip: 'Sesli Oku',
                  onPressed: () {
                    AccessibilityService.instance.speak(
                        'Adım $stepNumber: ${step.title}. ${step.description}');
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (step.imageUrl != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(step.imageUrl!,
                      height: 180, width: double.infinity, fit: BoxFit.cover),
                ),
              ),
            Text(
              step.description,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: isCompleted
                    ? YanYanaColors.textLight
                    : YanYanaColors.textMuted,
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              height: 50,
              label: isCompleted ? 'Adımı Tamamladım ✓' : 'Bu Adımı Yaptım',
              icon: isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked,
              gradient: isCompleted
                  ? const LinearGradient(
                      colors: [YanYanaColors.success, Color(0xFF16A34A)])
                  : primaryGradient,
              onPressed: () => _toggleStep(step),
            ),
          ],
        ),
      ),
    );
  }
}
