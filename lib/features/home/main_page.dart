import 'package:flutter/material.dart';
import 'package:yanyana_p/core/auth/email_verification_guard.dart';
import 'package:yanyana_p/core/services/backend_orchestrator.dart';
import 'package:yanyana_p/features/community/community_page.dart';
import 'package:yanyana_p/features/community/guide_donation_page.dart';
import 'package:yanyana_p/features/emergency/accessibility_page.dart';
import 'package:yanyana_p/features/home/home_page.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
import 'package:yanyana_p/features/home/main_tabs.dart';
import 'package:yanyana_p/core/services/auth_service.dart';
import 'package:yanyana_p/features/home/services/home_sos_handler.dart';
import 'package:yanyana_p/shared/models/user_role.dart';
import 'package:yanyana_p/features/home/widgets/main_bottom_nav_bar.dart';
import 'package:yanyana_p/features/home/widgets/main_sos_fab.dart';
import 'package:yanyana_p/features/home/widgets/ptt_recording_overlay.dart';
import 'package:yanyana_p/features/map/map_page.dart';
import 'package:yanyana_p/features/profile/profile_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  /// Alt menü + ortadaki SOS FAB için kaydırma boşluğu.
  static const double bottomContentPadding =
      MainBottomNavBar.barHeight + MainBottomNavBar.fabSize + 40;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = MainTabs.home;
  final _mapPageKey = GlobalKey<MapPageState>();
  bool _sosBusy = false;
  bool _pttRecording = false;

  late final List<Widget> _pages;

  int _unreadNotifications = 0;
  bool _profileIncomplete = false;
  bool _safetySetupIncomplete = false;

  int get _currentNavIndex => MainTabs.pageToNav(_currentIndex);

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(onTabChange: _onTabSelected),
      MapPage(key: _mapPageKey),
      const CommunityPage(),
      const GuideDonationPage(),
      const AccessibilityPage(),
      const ProfilePage(),
    ];
    _loadBadgeHints();
  }

  Future<void> _loadBadgeHints() async {
    try {
      final notifications = await BackendOrchestrator.instance.getNotifications();
      final user = BackendOrchestrator.instance.currentUser;
      if (!mounted) return;
      setState(() {
        _unreadNotifications =
            notifications.where((n) => !n.isRead).length;
        if (user != null) {
          var filled = 0;
          if (user.name.trim().isNotEmpty) filled++;
          if (user.about.trim().isNotEmpty) filled++;
          if (user.hasEmergencyContact) filled++;
          _profileIncomplete = filled < 2;
          _safetySetupIncomplete =
              !user.hasEmergencyContact ||
              EmailVerificationGuard.needsEmailVerification;
        }
      });
    } catch (_) {}
  }

  void _onNavSelected(int navIndex) {
    final page = MainTabs.navToPage(navIndex);
    if (page == null) return;
    _onTabSelected(page);
  }

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
    if (index == MainTabs.map) {
      _mapPageKey.currentState?.refreshEmergencyMarkers();
    }
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? HomePalette.softCoral : HomePalette.textDark,
      ),
    );
  }

  void _onPttStart() {
    if (_pttRecording) return;
    setState(() => _pttRecording = true);
  }

  void _onPttEnd() {
    if (!_pttRecording) return;
    setState(() => _pttRecording = false);
    _snack('Ses kaydı gönderildi (simülasyon).');
  }

  UserRole get _currentRole => UserRoleResolver.fromUser(
        BackendOrchestrator.instance.currentUser,
        firebaseAnonymous:
            AuthService.instance.firebaseUser?.isAnonymous ?? false,
      );

  Future<void> _onGlobalSos() async {
    if (_sosBusy) return;
    setState(() => _sosBusy = true);
    try {
      await HomeSosHandler.handle(
        context,
        _currentRole,
        onMessage: (m, {error = false}) => _snack(m, error: error),
      );
    } finally {
      if (mounted) setState(() => _sosBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomePalette.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          IndexedStack(
            index: _currentIndex,
            children: _pages,
          ),
          if (_pttRecording) const PttRecordingOverlay(),
        ],
      ),
      floatingActionButton: MainSosFab(
        busy: _sosBusy,
        onPressed: _onGlobalSos,
        onPttStart: _onPttStart,
        onPttEnd: _onPttEnd,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: MainBottomNavBar(
        currentNavIndex: _currentNavIndex,
        onNavSelected: _onNavSelected,
        unreadOnHome: _unreadNotifications > 0,
        profileBadge: _profileIncomplete,
        safetyBadge: _safetySetupIncomplete,
      ),
    );
  }
}
