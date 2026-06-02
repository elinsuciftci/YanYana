import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:yanyana_p/core/services/auth_service.dart';
import 'package:yanyana_p/core/services/backend_orchestrator.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/core/utils/app_utils.dart';
import 'package:yanyana_p/core/utils/password_strength.dart';
import 'package:yanyana_p/features/auth/legal_document_page.dart';
import 'package:yanyana_p/features/auth/widgets/account_type_selector.dart';
import 'package:yanyana_p/features/auth/widgets/auth_intro_benefits.dart';
import 'package:yanyana_p/features/auth/widgets/auth_trust_message.dart';
import 'package:yanyana_p/features/auth/widgets/forgot_password_dialog.dart';
import 'package:yanyana_p/features/auth/widgets/password_strength_indicator.dart';
import 'package:yanyana_p/features/auth/widgets/auth_scroll_behavior.dart';
import 'package:yanyana_p/features/auth/widgets/auth_typography.dart';
import 'package:yanyana_p/features/auth/widgets/recent_email_field.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/auth/services/biometric_auth_helper.dart';
import 'package:yanyana_p/core/services/admin_notification_trigger.dart';
import 'package:yanyana_p/features/auth/services/threat_mode_service.dart';
import 'package:yanyana_p/features/auth/widgets/login_emergency_sos_bar.dart';
import 'package:yanyana_p/features/auth/widgets/login_map_background.dart';
import 'package:yanyana_p/core/services/recent_accounts_service.dart';
import 'package:yanyana_p/features/home/widgets/scale_tap_wrapper.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).copyWith(
      scrollbarTheme: const ScrollbarThemeData(
        thumbVisibility: WidgetStatePropertyAll(false),
        trackVisibility: WidgetStatePropertyAll(false),
      ),
    );

    return Theme(
      data: theme,
      child: Scaffold(
      backgroundColor: YanYanaColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LoginMapBackground(),
          SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              flex: 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(compact: true),
                    const SizedBox(height: 8),
                    const AuthIntroBenefits(),
                  ],
                ),
              ),
            ),
            _buildTabBar(),
            Expanded(
              child: ScrollConfiguration(
                behavior: const AuthScrollBehavior(),
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    AutofillGroup(
                      child: _LoginForm(tabController: _tabController),
                    ),
                    AutofillGroup(
                      child: _RegisterForm(tabController: _tabController),
                    ),
                  ],
                ),
              ),
            ),
            LoginEmergencySosBar(
              loading: false,
              onGuestContinue: () async {
                try {
                  await BackendOrchestrator.instance.authService
                      .signInAnonymouslyAsGuest();
                } on AuthException catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.message)),
                  );
                }
              },
            ),
            _buildFooter(),
          ],
        ),
      ),
        ],
      ),
    ),
    );
  }

  Widget _buildHeader({bool compact = false}) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: compact ? 4 : 10),
      padding: EdgeInsets.fromLTRB(
        24,
        compact ? 18 : 28,
        24,
        compact ? 18 : 28,
      ),
      decoration: BoxDecoration(
        gradient: primaryGradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: HomeElevation.card,
      ),
      child: Column(
        children: [
          Container(
            width: compact ? 64 : 86,
            height: compact ? 64 : 86,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.diversity_1_rounded,
              color: Colors.white,
              size: compact ? 32 : 44,
            ),
          ),
          SizedBox(height: compact ? 10 : 16),
          Text(
            'YanYana',
            style: AuthTypography.brandTitle.copyWith(
              fontSize: compact ? 28 : 32,
            ),
          ),
          SizedBox(height: compact ? 6 : 8),
          Text(
            'Birlikte daha erişilebilir bir hayat.',
            textAlign: TextAlign.center,
            style: AuthTypography.brandSubtitle.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
      child: Container(
        height: 54,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: YanYanaColors.surfaceSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: YanYanaColors.border),
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            gradient: supportGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: YanYanaShadows.soft,
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelColor: Colors.white,
          unselectedLabelColor: YanYanaColors.textMuted,
          labelStyle: AuthTypography.tabLabel.copyWith(
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
          unselectedLabelStyle: AuthTypography.tabLabel.copyWith(
            fontWeight: FontWeight.w600,
            color: YanYanaColors.textMuted,
          ),
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: 'Giriş Yap'),
            Tab(text: 'Kayıt Ol'),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton(
            onPressed: () => LegalDocumentPage.openPrivacy(context),
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Gizlilik Politikası',
              style: TextStyle(
                color: YanYanaColors.textMuted.withValues(alpha: 0.85),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '·',
            style: TextStyle(
              color: YanYanaColors.textMuted.withValues(alpha: 0.5),
              fontSize: 12,
            ),
          ),
          TextButton(
            onPressed: () => LegalDocumentPage.openTerms(context),
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Kullanım Koşulları',
              style: TextStyle(
                color: YanYanaColors.textMuted.withValues(alpha: 0.85),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  final TabController tabController;

  const _LoginForm({required this.tabController});

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _obscure = true;
  bool _loading = false;
  bool _biometricAvailable = false;
  IconData _biometricIcon = Icons.fingerprint_rounded;

  @override
  void initState() {
    super.initState();
    _initBiometric();
  }

  Future<void> _initBiometric() async {
    final available = await BiometricAuthHelper.isAvailable();
    final type = await BiometricAuthHelper.preferredType();
    if (!mounted) return;
    setState(() {
      _biometricAvailable = available;
      if (type == BiometricType.face) {
        _biometricIcon = Icons.face_rounded;
      }
    });
  }

  Future<void> _biometricUnlock() async {
    if (!_biometricAvailable) {
      _showMessage(
        'Bu cihazda biyometrik giriş desteklenmiyor.',
        error: true,
      );
      return;
    }
    final ok = await BiometricAuthHelper.authenticate();
    if (!mounted) return;
    if (!ok) {
      _showMessage('Biyometrik doğrulama başarısız.', error: true);
      return;
    }
    final recent = await RecentAccountsService.instance.getRecentEmails();
    if (!mounted) return;
    if (recent.isNotEmpty) {
      _emailCtrl.text = recent.first;
      _showMessage(
        'Doğrulandı. Kayıtlı e-posta dolduruldu; şifrenizi girin.',
      );
    } else {
      _showMessage(
        'Doğrulandı. Lütfen e-posta ve şifrenizi girin.',
      );
    }
  }

  Future<void> _guestSignIn() async {
    setState(() => _loading = true);
    try {
      await BackendOrchestrator.instance.authService.signInAnonymouslyAsGuest();
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage('Misafir olarak devam ediyorsunuz.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      final msg = e is AuthException
          ? e.message
          : 'Misafir girişi yapılamadı.';
      _showMessage(msg, error: true);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: error ? YanYanaColors.sos : YanYanaColors.textDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      await BackendOrchestrator.instance.authService.signInWithGoogle();
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      final msg = e is AuthException
          ? e.message
          : 'Google ile giriş yapılamadı.';
      _showMessage(msg, error: true);
    }
  }

  Future<void> _openForgotPassword() async {
    final sent = await showForgotPasswordDialog(
      context: context,
      initialEmail: _emailCtrl.text.trim(),
    );
    if (sent == true && mounted) {
      _showMessage(
        'Eğer bu e-posta kayıtlıysa, şifre sıfırlama bağlantısı gönderildi. Gelen kutunuzu ve spam klasörünü kontrol edin.',
      );
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    // Web: tam e-postanın DOM'a yazılması ve Chrome şifre kaydı için.
    FocusScope.of(context).unfocus();
    await Future<void>.delayed(Duration.zero);

    setState(() => _loading = true);

    try {
      final password = _passCtrl.text;
      if (ThreatModeService.isDuressPassword(password)) {
        ThreatModeService.instance.activate();
        await AdminNotificationTrigger.instance.notifyEmergencySignal(
          detail: 'Tehdit şifresi (9999) ile giriş.',
        );
        await BackendOrchestrator.instance.authService
            .signInAnonymouslyAsGuest();
        if (!mounted) return;
        setState(() => _loading = false);
        return;
      }

      ThreatModeService.instance.deactivate();
      await BackendOrchestrator.instance.authService.signInWithEmailAndPassword(
        _emailCtrl.text.trim(),
        password,
      );
      if (!mounted) return;
      TextInput.finishAutofillContext(shouldSave: true);
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      final msg = e is AuthException
          ? e.message
          : 'Giriş yapılamadı. Lütfen tekrar deneyin.';
      _showMessage(msg, error: true);
    }
  }

  Widget _googleButton(VoidCallback? onPressed) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        backgroundColor: YanYanaColors.surface,
        side: const BorderSide(color: YanYanaColors.border, width: 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 0,
        shadowColor: Colors.transparent,
      ).copyWith(
        overlayColor: WidgetStateProperty.all(
          Colors.black.withValues(alpha: 0.05),
        ),
      ),
      icon: Icon(
        Icons.g_mobiledata_rounded,
        size: 28,
        color: YanYanaColors.textDark.withValues(alpha: 0.85),
      ),
      label: const Text(
        'Google ile devam et',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: YanYanaColors.textDark,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const AuthScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
      key: _formKey,
      child: IgnorePointer(
        ignoring: _loading,
        child: Opacity(
          opacity: _loading ? 0.65 : 1,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            RecentEmailField(
              controller: _emailCtrl,
              forLogin: true,
            ),
            const SizedBox(height: 16),
            YanYanaTextField(
              controller: _passCtrl,
              label: 'Şifre',
              hint: 'Şifrenizi girin',
              icon: Icons.lock_outline_rounded,
              obscureText: _obscure,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_biometricAvailable)
                    Semantics(
                      button: true,
                      label: 'Biyometrik giriş',
                      child: IconButton(
                        icon: Icon(
                          _biometricIcon,
                          color: YanYanaColors.primary,
                          size: 22,
                        ),
                        onPressed: _loading ? null : _biometricUnlock,
                      ),
                    ),
                  Semantics(
                    button: true,
                    label: _obscure ? 'Şifreyi göster' : 'Şifreyi gizle',
                    child: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: YanYanaColors.textMuted,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ],
              ),
              validator: AppUtils.validateLoginPassword,
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _loading ? null : _openForgotPassword,
                style: TextButton.styleFrom(
                  foregroundColor: YanYanaColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  minimumSize: const Size(44, 44),
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
                child: const Text(
                  'Şifremi Unuttum',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Semantics(
              button: true,
              label: 'Giriş Yap',
              child: ScaleTapWrapper(
                onTap: _loading ? null : _login,
                enableRipple: false,
                borderRadius: BorderRadius.circular(18),
                child: GradientButton(
                  label: 'Giriş Yap',
                  icon: Icons.arrow_forward_rounded,
                  isLoading: _loading,
                  onPressed: _login,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _loading ? null : _guestSignIn,
                child: Text(
                  'Misafir Girişi / Anonim Devam Et',
                  style: AuthTypography.link.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              label: 'Google ile devam et',
              child: ScaleTapWrapper(
                onTap: _loading ? null : _signInWithGoogle,
                borderRadius: BorderRadius.circular(14),
                child: _googleButton(null),
              ),
            ),
            const SizedBox(height: 12),
            const AuthTrustMessage(),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Hesabın yok mu? ',
                  style: TextStyle(
                    color: YanYanaColors.textMuted,
                    fontSize: 14,
                  ),
                ),
                GestureDetector(
                  onTap: () => widget.tabController.animateTo(1),
                  child: const Text(
                    'Kayıt Ol',
                    style: TextStyle(
                      color: YanYanaColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
              ],
            ),
        ),
      ),
        ),
      ),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  final TabController tabController;

  const _RegisterForm({required this.tabController});

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  
  final _businessOwnerCtrl = TextEditingController();
  final _businessLocationCtrl = TextEditingController();
  final _businessPhoneCtrl = TextEditingController();

  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  bool _acceptedTerms = false;

  String _registerIntent = RegisterIntent.regularUser;
  PasswordStrength _passwordStrength = PasswordStrength.evaluate('');

  bool get _passwordsMatch =>
      _confirmCtrl.text.isNotEmpty && _confirmCtrl.text == _passCtrl.text;

  @override
  void initState() {
    super.initState();
    _passCtrl.addListener(_onPasswordFieldsChanged);
    _confirmCtrl.addListener(_onPasswordFieldsChanged);
  }

  void _onPasswordFieldsChanged() {
    setState(() {
      _passwordStrength = PasswordStrength.evaluate(_passCtrl.text);
    });
  }

  @override
  void dispose() {
    _passCtrl.removeListener(_onPasswordFieldsChanged);
    _confirmCtrl.removeListener(_onPasswordFieldsChanged);
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _businessOwnerCtrl.dispose();
    _businessLocationCtrl.dispose();
    _businessPhoneCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: error ? YanYanaColors.sos : YanYanaColors.textDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _signInWithGoogle() async {
    if (!_acceptedTerms) {
      _showMessage(
        'Devam etmek için kullanım koşullarını ve gizlilik politikasını kabul etmelisiniz.',
        error: true,
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await BackendOrchestrator.instance.authService.signInWithGoogle(
        registerIntent: _registerIntent,
      );
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      final msg = e is AuthException
          ? e.message
          : 'Google ile kayıt yapılamadı.';
      _showMessage(msg, error: true);
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      _showMessage(
        'Devam etmek için kullanım koşullarını ve gizlilik politikasını kabul etmelisiniz.',
        error: true,
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await BackendOrchestrator.instance.authService.registerWithEmailAndPassword(
        _nameCtrl.text.trim(),
        _emailCtrl.text.trim(),
        _passCtrl.text,
        _registerIntent,
        businessName: _registerIntent == RegisterIntent.business ? _nameCtrl.text.trim() : null,
        businessOwner: _registerIntent == RegisterIntent.business ? _businessOwnerCtrl.text.trim() : null,
        businessLocation: _registerIntent == RegisterIntent.business ? _businessLocationCtrl.text.trim() : null,
        businessPhone: _registerIntent == RegisterIntent.business ? _businessPhoneCtrl.text.trim() : null,
      );
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage(
        'Kayıt tamamlandı. Doğrulama e-postası gönderildi (spam klasörünü de kontrol edin).',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      final msg = e is AuthException
          ? e.message
          : 'Kayıt tamamlanamadı. Lütfen tekrar deneyin.';
      _showMessage(msg, error: true);
    }
  }

  Widget _googleButton(VoidCallback? onPressed) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        backgroundColor: YanYanaColors.surface,
        side: const BorderSide(color: YanYanaColors.border, width: 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 0,
        shadowColor: Colors.transparent,
      ).copyWith(
        overlayColor: WidgetStateProperty.all(
          Colors.black.withValues(alpha: 0.05),
        ),
      ),
      icon: Icon(
        Icons.g_mobiledata_rounded,
        size: 28,
        color: YanYanaColors.textDark.withValues(alpha: 0.85),
      ),
      label: const Text(
        'Google ile devam et',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: YanYanaColors.textDark,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const AuthScrollBehavior(),
      child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Form(
        key: _formKey,
        child: IgnorePointer(
          ignoring: _loading,
          child: Opacity(
            opacity: _loading ? 0.65 : 1,
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AccountTypeSelector(
              selected: _registerIntent,
              enabled: !_loading,
              onChanged: (v) {
                if (v == _registerIntent) return;
                setState(() => _registerIntent = v);
              },
            ),
            if (_registerIntent == RegisterIntent.volunteerApply) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: YanYanaColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: YanYanaColors.secondary.withValues(alpha: 0.35),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: YanYanaColors.secondary,
                      size: 22,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Gönüllü başvurun alınacaktır. Yönetici onayından sonra '
                        'gönüllü özellikleri açılır; onay öncesi bazı işlemler sınırlı olabilir.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: YanYanaColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            YanYanaTextField(
              controller: _nameCtrl,
              label: _registerIntent == RegisterIntent.business ? 'İşletme Adı' : 'Ad Soyad',
              hint: _registerIntent == RegisterIntent.business ? 'İşletmenizin adını girin' : 'Adınızı girin',
              icon: _registerIntent == RegisterIntent.business ? Icons.storefront_rounded : Icons.person_outline_rounded,
              autofillHints: const [AutofillHints.name],
              validator: (v) {
                if (_registerIntent == RegisterIntent.business) {
                  return AppUtils.validateBusinessName(v);
                }
                if (v == null || v.trim().isEmpty) {
                  return 'Ad soyad boş bırakılamaz';
                }
                return null;
              },
            ),
            if (_registerIntent == RegisterIntent.business) ...[
              const SizedBox(height: 12),
              YanYanaTextField(
                controller: _businessOwnerCtrl,
                label: 'İşletme Sahibinin Adı Soyadı',
                hint: 'İşletme sahibinin adını girin',
                icon: Icons.person_outline_rounded,
                autofillHints: const [AutofillHints.name],
                validator: AppUtils.validateBusinessOwner,
              ),
              const SizedBox(height: 12),
              YanYanaTextField(
                controller: _businessLocationCtrl,
                label: 'İşletme Açık Adresi',
                hint: 'Adresinizi girin',
                icon: Icons.location_on_outlined,
                validator: AppUtils.validateBusinessAddress,
              ),
              const SizedBox(height: 12),
              YanYanaTextField(
                controller: _businessPhoneCtrl,
                label: 'İşletme İletişim Numarası',
                hint: 'Telefon numaranızı girin',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                validator: AppUtils.validateBusinessPhone,
              ),
            ],
            const SizedBox(height: 12),
            YanYanaTextField(
              controller: _emailCtrl,
              label: 'E-posta',
              hint: 'ornek@mail.com',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              validator: AppUtils.validateEmailField,
            ),
            const SizedBox(height: 12),
            YanYanaTextField(
              controller: _passCtrl,
              label: 'Şifre',
              hint: 'En az 8 karakter, 1 büyük harf, 1 sembol, 1 rakam',
              icon: Icons.lock_outline_rounded,
              obscureText: _obscurePass,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              suffixIcon: Semantics(
                button: true,
                label: _obscurePass ? 'Şifreyi göster' : 'Şifreyi gizle',
                child: IconButton(
                  icon: Icon(
                    _obscurePass
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: YanYanaColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() => _obscurePass = !_obscurePass);
                  },
                ),
              ),
              validator: AppUtils.validateRegisterPassword,
            ),
            const SizedBox(height: 8),
            PasswordStrengthIndicator(
              strength: _passwordStrength,
              passwordsMatch:
                  _confirmCtrl.text.isEmpty ? null : _passwordsMatch,
            ),
            const SizedBox(height: 12),
            YanYanaTextField(
              controller: _confirmCtrl,
              label: 'Şifre Tekrar',
              hint: 'Şifrenizi tekrar girin',
              icon: Icons.lock_outline_rounded,
              obscureText: _obscureConfirm,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              suffixIcon: Semantics(
                button: true,
                label: _obscureConfirm ? 'Şifreyi göster' : 'Şifreyi gizle',
                child: IconButton(
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: YanYanaColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() => _obscureConfirm = !_obscureConfirm);
                  },
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Şifre tekrar boş bırakılamaz';
                }
                if (v != _passCtrl.text) {
                  return 'Şifreler eşleşmiyor';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Semantics(
              checked: _acceptedTerms,
              label: 'Kullanım koşullarını kabul ediyorum',
              child: CheckboxListTile(
                value: _acceptedTerms,
                onChanged: _loading
                    ? null
                    : (v) => setState(() => _acceptedTerms = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Kabul ediyorum: ',
                      style: TextStyle(fontSize: 13),
                    ),
                    GestureDetector(
                      onTap: () => LegalDocumentPage.openTerms(context),
                      child: const Text(
                        'Kullanım Koşulları',
                        style: TextStyle(
                          color: YanYanaColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Text(' ve ', style: TextStyle(fontSize: 13)),
                    GestureDetector(
                      onTap: () => LegalDocumentPage.openPrivacy(context),
                      child: const Text(
                        'Gizlilik Politikası',
                        style: TextStyle(
                          color: YanYanaColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              label: 'Kayıt Ol',
              child: ScaleTapWrapper(
                onTap: _loading ? null : _register,
                enableRipple: false,
                borderRadius: BorderRadius.circular(18),
                child: GradientButton(
                  label: 'Kayıt Ol',
                  icon: Icons.person_add_alt_1_rounded,
                  isLoading: _loading,
                  onPressed: _register,
                  gradient: supportGradient,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              button: true,
              label: 'Google ile devam et',
              child: ScaleTapWrapper(
                onTap: _loading ? null : _signInWithGoogle,
                borderRadius: BorderRadius.circular(14),
                child: _googleButton(null),
              ),
            ),
            const SizedBox(height: 16),
            const AuthTrustMessage(),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Zaten hesabın var mı? ',
                  style: TextStyle(
                    color: YanYanaColors.textMuted,
                    fontSize: 14,
                  ),
                ),
                GestureDetector(
                  onTap: () => widget.tabController.animateTo(0),
                  child: const Text(
                    'Giriş Yap',
                    style: TextStyle(
                      color: YanYanaColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
