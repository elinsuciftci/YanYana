import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
import 'package:yanyana_p/features/home/home_typography.dart';
class HomeQuickAccessGrid extends StatelessWidget {
  const HomeQuickAccessGrid({
    super.key,
    required this.onEmergency,
    required this.onSafeCall,
    required this.onMap,
    required this.onCommunity,
  });

  final VoidCallback onEmergency;
  final VoidCallback onSafeCall;
  final VoidCallback onMap;
  final VoidCallback onCommunity;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.22,
      children: [
        _QuickTile(
          icon: Icons.emergency_rounded,
          iconColor: HomePalette.softCoral,
          background: HomePalette.softPink,
          title: 'Acil Destek',
          subtitle: 'Hızlı SOS ve Yardım İste',
          onTap: onEmergency,
        ),
        _QuickTile(
          icon: Icons.call_rounded,
          iconColor: const Color(0xFF3B82F6),
          background: HomePalette.softBlue,
          title: 'Güvenli Arama',
          subtitle: 'Hızlı iletişim kaydı',
          onTap: onSafeCall,
        ),
        _QuickTile(
          icon: Icons.map_rounded,
          iconColor: HomePalette.primary,
          background: HomePalette.lavender,
          title: 'Harita',
          subtitle: 'Güvenli ve erişilebilir yerleri keşfet',
          onTap: onMap,
        ),
        _QuickTile(
          icon: Icons.forum_rounded,
          iconColor: const Color(0xFF14B8A6),
          background: HomePalette.softMint,
          title: 'Topluluk',
          subtitle: 'Soru sor, paylaş',
          onTap: onCommunity,
        ),
      ],
    );
  }
}

class _QuickTile extends StatefulWidget {
  const _QuickTile({
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color background;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  State<_QuickTile> createState() => _QuickTileState();
}

class _QuickTileState extends State<_QuickTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          borderRadius: BorderRadius.circular(20),
          splashColor: Colors.black.withValues(alpha: 0.06),
          highlightColor: Colors.black.withValues(alpha: 0.03),
          child: Ink(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
              boxShadow: HomeElevation.tile,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 48,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: HomeElevation.tile,
                      ),
                      child: Icon(
                        widget.icon,
                        color: widget.iconColor,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeTypography.tileTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: HomeTypography.tileSubtitle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
