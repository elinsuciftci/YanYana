import 'dart:async';

import 'package:flutter/material.dart';
import 'package:yanyana_p/core/services/auth_service.dart';
import 'package:yanyana_p/core/services/backend_orchestrator.dart';
import 'package:yanyana_p/core/services/location_service.dart';
import 'package:yanyana_p/features/auth/services/threat_mode_service.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
import 'package:yanyana_p/features/home/main_page.dart';
import 'package:yanyana_p/features/home/main_tabs.dart';
import 'package:yanyana_p/features/home/models/home_dashboard_models.dart';
import 'package:yanyana_p/features/home/services/home_sos_handler.dart';
import 'package:yanyana_p/features/home/services/home_threat_loader.dart';
import 'package:yanyana_p/features/home/utils/home_profile_completion.dart';
import 'package:yanyana_p/features/home/widgets/home_screen/home_accessibility_toggles_strip.dart';
import 'package:yanyana_p/features/home/widgets/home_screen/home_campaign_banner.dart';
import 'package:yanyana_p/features/home/widgets/home_screen/home_community_motivation_section.dart';
import 'package:yanyana_p/features/home/widgets/home_screen/home_emergency_actions_row.dart';
import 'package:yanyana_p/features/home/widgets/home_screen/home_nearby_places_section.dart';
import 'package:yanyana_p/features/home/widgets/home_screen/home_physio_streak_card.dart';
import 'package:yanyana_p/features/home/widgets/home_screen/home_profile_header_card.dart';
import 'package:yanyana_p/features/home/widgets/home_screen/home_role_flow_card.dart';
import 'package:yanyana_p/shared/models/accessible_place.dart';
import 'package:yanyana_p/shared/models/app_user.dart';
import 'package:yanyana_p/shared/models/user_role.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.currentRole,
    this.onTabChange,
    @Deprecated('Use onTabChange') this.onTabSelected,
  });

  /// Test / parent override; yoksa [AppUser] üzerinden çözülür.
  final UserRole? currentRole;

  final void Function(int index)? onTabChange;

  @Deprecated('Use onTabChange')
  final void Function(int index)? onTabSelected;

  void Function(int index)? get _tabNavigator =>
      onTabChange ?? onTabSelected;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _backend = BackendOrchestrator.instance;
  final _locationService = const LocationService();

  bool _loading = true;
  bool _sosBusy = false;
  bool _voiceReadingOn = false;
  bool _liveCaptionOn = false;
  int _streakDays = 0;
  bool _physioCompletedToday = false;
  final int _activeVolunteers = 4;

  AppUser? _user;
  List<AccessiblePlace> _places = const [];
  Timer? _threatLocationTimer;

  static const _navClearance = MainPage.bottomContentPadding;

  static const _defaultQuote = HomeQuotePreview(
    text: 'Kimse tek başına güçlü olmak zorunda değil.',
    author: 'dilara duymaz',
  );

  static const _defaultRoom = HomeCommunityRoomPreview(
    name: 'cmp494 proje odası',
    memberCount: 3,
  );

  static const _defaultCampaign = HomeCampaignPreview(
    title: 'aaa',
    raised: 1000,
    goal: 1444,
  );

  UserRole get _role {
    if (widget.currentRole != null) return widget.currentRole!;
    return UserRoleResolver.fromUser(
      _user,
      firebaseAnonymous:
          AuthService.instance.firebaseUser?.isAnonymous ?? false,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    if (HomeThreatLoader.isActive) {
      _threatLocationTimer =
          HomeThreatLoader.startSilentLocationWatch(_locationService);
    }
  }

  @override
  void dispose() {
    _threatLocationTimer?.cancel();
    super.dispose();
  }

  bool get _underThreat => ThreatModeService.instance.isUnderThreat;

  void _goToTab(int index) => widget._tabNavigator?.call(index);

  Future<void> _onGuestSignUp() async {
    await AuthService.instance.signOut();
  }

  Future<void> _loadDashboard() async {
    setState(() => _loading = true);

    if (_underThreat) {
      final base = _backend.currentUser;
      if (!mounted) return;
      setState(() {
        _user = HomeThreatLoader.simulatedUser(base);
        _places = HomeThreatLoader.simulatedPlaces();
        _loading = false;
      });
      return;
    }

    try {
      final user = _backend.currentUser;
      final places = await _backend.getAccessiblePlaces();
      if (!mounted) return;
      setState(() {
        _user = user;
        _places = places.isNotEmpty ? places : HomeThreatLoader.simulatedPlaces();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _user = _backend.currentUser;
        _places = HomeThreatLoader.simulatedPlaces();
        _loading = false;
      });
    }
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? const Color(0xFFEF4444) : HomePalette.textDark,
      ),
    );
  }

  Future<void> _onSos() async {
    if (_sosBusy) return;
    setState(() => _sosBusy = true);
    try {
      await HomeSosHandler.handle(
        context,
        _role,
        onMessage: (m, {error = false}) => _snack(m, error: error),
      );
    } finally {
      if (mounted) setState(() => _sosBusy = false);
    }
  }

  void _onMapFocus({AccessiblePlace? place}) {
    _goToTab(MainTabs.map);
    final label = place?.name ?? 'Yakın destek noktaları';
    _snack('Harita: $label odaklanıyor.');
  }

  void _onCompletePhysio() {
    setState(() {
      _streakDays += 1;
      _physioCompletedToday = true;
    });
    _snack('Tebrikler! Günlük serin $_streakDays güne ulaştı.');
  }

  List<Widget> _buildRoleBasedSections() {
    final role = _role;
    final sections = <Widget>[
      _buildProfileHeader(),
      const SizedBox(height: 14),
      _buildAccessibilityToggles(),
      const SizedBox(height: 16),
      _buildEmergencyActions(),
    ];

    if (role.showsRoleFlowCard) {
      sections.addAll([
        const SizedBox(height: 16),
        _buildRoleFlowCard(),
      ]);
    }

    if (role.showsPhysioCard) {
      sections.addAll([
        const SizedBox(height: 16),
        _buildFizikTedaviCard(),
      ]);
    }

    sections.addAll([
      const SizedBox(height: 20),
      _buildNearbyPlaces(),
      const SizedBox(height: 20),
      _buildCommunitySection(),
      const SizedBox(height: 20),
      _buildCampaignBanner(),
    ]);

    return sections;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomePalette.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboard,
          color: HomePalette.primary,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, _navClearance),
                  children: _buildRoleBasedSections(),
                ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return HomeProfileHeaderCard(
      user: _user,
      role: _role,
      profilePercent: HomeProfileCompletion.percent(_user),
      onOpenProfile: () => _goToTab(MainTabs.profile),
      onGuestSignUp: _onGuestSignUp,
    );
  }

  Widget _buildAccessibilityToggles() {
    return HomeAccessibilityTogglesStrip(
      voiceReadingOn: _voiceReadingOn,
      liveCaptionOn: _liveCaptionOn,
      onVoiceReadingChanged: (v) => setState(() => _voiceReadingOn = v),
      onLiveCaptionChanged: (v) => setState(() => _liveCaptionOn = v),
      onOpenAccessibilityTab: () => _goToTab(MainTabs.accessibility),
    );
  }

  Widget _buildEmergencyActions() {
    return HomeEmergencyActionsRow(
      sosBusy: _sosBusy,
      onSos: _onSos,
      onSafeCall: () => _goToTab(MainTabs.accessibility),
    );
  }

  Widget _buildRoleFlowCard() {
    return HomeRoleFlowCard(
      role: _role,
      activeVolunteerCount: _activeVolunteers,
      onOpenMap: () => _onMapFocus(),
      onOpenProfile: () => _goToTab(
        _role == UserRole.normal ? MainTabs.community : MainTabs.profile,
      ),
    );
  }

  Widget _buildFizikTedaviCard() {
    return HomePhysioStreakCard(
      streakDays: _streakDays,
      completedToday: _physioCompletedToday,
      onComplete: _onCompletePhysio,
    );
  }

  Widget _buildNearbyPlaces() {
    return HomeNearbyPlacesSection(
      places: _places,
      onSeeAll: () => _onMapFocus(),
      onPlaceTap: (p) => _onMapFocus(place: p),
    );
  }

  Widget _buildCommunitySection() {
    return HomeCommunityMotivationSection(
      quote: _defaultQuote,
      room: _defaultRoom,
      onOpenRoom: () => _goToTab(MainTabs.community),
    );
  }

  Widget _buildCampaignBanner() {
    return HomeCampaignBanner(
      campaign: _defaultCampaign,
      onDonate: () => _goToTab(MainTabs.guide),
    );
  }
}
