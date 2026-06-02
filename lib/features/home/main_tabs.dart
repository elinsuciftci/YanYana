/// Sayfa indeksleri (IndexedStack) ve alt menü indeksleri (SOS boşluğu ortada).
abstract final class MainTabs {
  // —— Sayfa / IndexedStack (0–5) ——
  static const int home = 0;
  static const int map = 1;
  static const int community = 2;
  static const int guide = 3;
  static const int accessibility = 4;
  static const int profile = 5;

  // —— BottomNavigationBar (0–6, ortada SOS yuvası) ——
  static const int navHome = 0;
  static const int navMap = 1;
  static const int navCommunity = 2;
  static const int navSosSlot = 3;
  static const int navGuide = 4;
  static const int navAccessibility = 5;
  static const int navProfile = 6;

  static int pageToNav(int pageIndex) {
    if (pageIndex < navSosSlot) return pageIndex;
    return pageIndex + 1;
  }

  /// SOS yuvası için `null` döner.
  static int? navToPage(int navIndex) {
    if (navIndex == navSosSlot) return null;
    if (navIndex < navSosSlot) return navIndex;
    return navIndex - 1;
  }
}
