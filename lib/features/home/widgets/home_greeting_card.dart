import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
import 'package:yanyana_p/features/home/home_typography.dart';
import 'package:yanyana_p/features/home/widgets/scale_tap_wrapper.dart';

class HomeGreetingCard extends StatefulWidget {
  const HomeGreetingCard({
    super.key,
    required this.firstName,
    required this.profilePercent,
    required this.profileComplete,
    required this.hasEmergency,
    required this.communityActive,
    this.showCompleteAction = false,
    this.onCompleteTap,
  });

  final String firstName;
  final int profilePercent;
  final bool profileComplete;
  final bool hasEmergency;
  final bool communityActive;
  final bool showCompleteAction;
  final VoidCallback? onCompleteTap;

  @override
  State<HomeGreetingCard> createState() => _HomeGreetingCardState();
}

class _HomeGreetingCardState extends State<HomeGreetingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _progressAnim = Tween<double>(
      begin: 0,
      end: widget.profilePercent / 100,
    ).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeOutCubic),
    );
    _progressController.forward();
  }

  @override
  void didUpdateWidget(HomeGreetingCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profilePercent != widget.profilePercent) {
      _progressAnim = Tween<double>(
        begin: _progressAnim.value,
        end: widget.profilePercent / 100,
      ).animate(
        CurvedAnimation(
          parent: _progressController,
          curve: Curves.easeOutCubic,
        ),
      );
      _progressController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final greeting = widget.firstName.isEmpty
        ? 'Merhaba 👋'
        : 'Merhaba, ${widget.firstName} 👋';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      decoration: BoxDecoration(
        gradient: HomePalette.greetingGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: HomeElevation.card,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -8,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: HomePalette.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: HomeTypography.greetingTitle),
              const SizedBox(height: 6),
              Text(
                widget.profileComplete
                    ? 'Bugün güvende hissetmek için hazırsın.'
                    : 'Profilini tamamlayarak desteği kişiselleştirebilirsin.',
                style: HomeTypography.greetingBody,
              ),
              if (!widget.profileComplete) ...[
                const SizedBox(height: 12),
                AnimatedBuilder(
                  animation: _progressAnim,
                  builder: (context, _) {
                    final animatedPercent =
                        (_progressAnim.value * 100).round().clamp(0, 100);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _progressAnim.value,
                            minHeight: 7,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.65),
                            color: HomePalette.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Profil tamamlanma: %$animatedPercent',
                          style: HomeTypography.caption.copyWith(
                            fontWeight: FontWeight.w800,
                            color: HomePalette.primary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
              if (widget.showCompleteAction && widget.onCompleteTap != null) ...[
                const SizedBox(height: 10),
                ScaleTapWrapper(
                  onTap: widget.onCompleteTap,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: HomePalette.primary.withValues(alpha: 0.25),
                      ),
                      boxShadow: HomeElevation.tile,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: HomePalette.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Eksikleri tamamla',
                          style: HomeTypography.caption.copyWith(
                            fontWeight: FontWeight.w800,
                            color: HomePalette.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _StatusChip(
                    icon: widget.hasEmergency
                        ? Icons.check_circle_rounded
                        : Icons.warning_amber_rounded,
                    label: widget.hasEmergency
                        ? 'Acil kişi kayıtlı'
                        : 'Acil kişi eksik',
                    color: widget.hasEmergency
                        ? HomePalette.softMint
                        : HomePalette.softPink,
                    iconColor: widget.hasEmergency
                        ? const Color(0xFF14B8A6)
                        : HomePalette.softCoral,
                  ),
                  if (!widget.profileComplete)
                    const _StatusChip(
                      icon: Icons.edit_note_rounded,
                      label: 'Profilini tamamla',
                      color: HomePalette.softYellow,
                      iconColor: Color(0xFFF59E0B),
                    ),
                  _StatusChip(
                    icon: widget.communityActive
                        ? Icons.groups_rounded
                        : Icons.groups_rounded,
                    label: widget.communityActive
                        ? 'Topluluk hazır'
                        : 'Topluluğa katıl',
                    color: HomePalette.softBlue,
                    iconColor: const Color(0xFF3B82F6),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
        boxShadow: HomeElevation.tile,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Text(label, style: HomeTypography.chipLabel),
        ],
      ),
    );
  }
}
