import 'package:flutter/material.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
import 'package:yanyana_p/features/home/main_tabs.dart';

/// Alt menü: ortada boş slot (SOS FAB için), yanlarda simetrik sekmeler.
class MainBottomNavBar extends StatelessWidget {
  const MainBottomNavBar({
    super.key,
    required this.currentNavIndex,
    required this.onNavSelected,
    this.unreadOnHome = false,
    this.profileBadge = false,
    this.safetyBadge = false,
  });

  /// [MainTabs.navSosSlot] dahil 0–6 arası alt menü indeksi.
  final int currentNavIndex;
  final ValueChanged<int> onNavSelected;
  final bool unreadOnHome;
  final bool profileBadge;
  final bool safetyBadge;

  static const double barHeight = 64;
  static const double fabSize = 58;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      height: barHeight + bottomInset,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: YanYanaColors.surface,
        boxShadow: HomeElevation.nav,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: HomePalette.primary,
        unselectedItemColor: HomePalette.textMuted,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        currentIndex: currentNavIndex,
        onTap: onNavSelected,
        items: [
          _item(
            icon: Icons.home_rounded,
            label: 'Ana',
            selected: currentNavIndex == MainTabs.navHome,
            showBadge: unreadOnHome,
          ),
          _item(
            icon: Icons.map_rounded,
            label: 'Harita',
            selected: currentNavIndex == MainTabs.navMap,
          ),
          _item(
            icon: Icons.groups_rounded,
            label: 'Topluluk',
            selected: currentNavIndex == MainTabs.navCommunity,
          ),
          const BottomNavigationBarItem(
            icon: SizedBox.shrink(),
            label: '',
          ),
          _item(
            icon: Icons.menu_book_rounded,
            label: 'Rehber',
            selected: currentNavIndex == MainTabs.navGuide,
          ),
          _item(
            icon: Icons.accessibility_new_rounded,
            label: 'Erişim',
            selected: currentNavIndex == MainTabs.navAccessibility,
            showBadge: safetyBadge,
          ),
          _item(
            icon: Icons.person_rounded,
            label: 'Profil',
            selected: currentNavIndex == MainTabs.navProfile,
            showBadge: profileBadge,
          ),
        ],
      ),
    );
  }

  BottomNavigationBarItem _item({
    required IconData icon,
    required String label,
    required bool selected,
    bool showBadge = false,
  }) {
    return BottomNavigationBarItem(
      icon: Badge(
        isLabelVisible: showBadge,
        smallSize: 7,
        child: Icon(icon, size: selected ? 26 : 24),
      ),
      label: label,
    );
  }
}
