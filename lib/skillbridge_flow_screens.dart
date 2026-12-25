import 'features/shared/orbit_navigation.dart';
import 'features/shared/orbit_session.dart';
import 'features/shared/design_tokens.dart';
import 'features/orbit_screens.dart';

// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import 'profile_setup_screen.dart';
import 'sign_up_screen.dart';
import 'initial_evidence_review_screen.dart';
import 'skillbridge_route_names.dart';
import 'features/shared/product_workflow_store.dart';
import 'features/shared/workflow_widgets.dart';
import 'features/opportunities/presentation/opportunity_workflow_screens.dart';
import 'features/applications/presentation/application_workflow_screens.dart';
import 'features/missions/presentation/mission_workflow_screens.dart';
import 'features/agent/presentation/demo_service_screens.dart';
import 'features/authentication/data/local_auth_repository.dart';
import 'features/backend/auth_service.dart';
import 'features/backend/backend_services.dart';
import 'features/backend/connected_backend_screens.dart';
import 'features/opportunities/domain/opportunity.dart';

/// Named route IDs follow the Figma frame map. Demo fixtures are used only
/// when the app is explicitly running without Supabase configuration.
abstract final class SkillBridgeRoutes {
  static const splash = SkillBridgeRouteNames.splash;
  static const onboarding = SkillBridgeRouteNames.onboarding;
  static const signup = SkillBridgeRouteNames.signup;
  static const login = SkillBridgeRouteNames.login;
  static const emailVerification = SkillBridgeRouteNames.emailVerification;
  static const profileSetup = SkillBridgeRouteNames.profileSetup;
  static const evidenceReview = SkillBridgeRouteNames.evidenceReview;
  static const careerGoal = SkillBridgeRouteNames.careerGoal;
  static const skillAnalysis = SkillBridgeRouteNames.skillAnalysis;
  static const skillGap = SkillBridgeRouteNames.skillGap;
  static const home = SkillBridgeRouteNames.home;
  static const roadmap = SkillBridgeRouteNames.roadmap;
  static const opportunities = SkillBridgeRouteNames.opportunities;
  static const activity = SkillBridgeRouteNames.activity;
  static const profilePrivacy = SkillBridgeRouteNames.profilePrivacy;
  static const opportunitySearch = SkillBridgeRouteNames.opportunitySearch;
  static const opportunityDetail = SkillBridgeRouteNames.opportunityDetail;
  static const skillMatch = SkillBridgeRouteNames.skillMatch;
  static const applicationAssistant =
      SkillBridgeRouteNames.applicationAssistant;
  static const applicationApproval = SkillBridgeRouteNames.applicationApproval;
  static const applicationTracking = SkillBridgeRouteNames.applicationTracking;
  static const missionDetail = SkillBridgeRouteNames.missionDetail;
  static const missionApproval = SkillBridgeRouteNames.missionApproval;
  static const approvalEdit = SkillBridgeRouteNames.approvalEdit;
  static const notifications = SkillBridgeRouteNames.notifications;
  static const evidenceHistory = SkillBridgeRouteNames.evidenceHistory;
  static const forgotPassword = SkillBridgeRouteNames.forgotPassword;
  static const recoveryCode = SkillBridgeRouteNames.recoveryCode;
  static const careerBridge = SkillBridgeRouteNames.careerBridge;

  static Route<dynamic>? onGenerateRoute(
    RouteSettings settings, {
    ProductWorkflowStore? store,
    AuthService? authService,
  }) {
    const protectedRoutes = {
      profileSetup,
      evidenceReview,
      careerGoal,
      skillAnalysis,
      skillGap,
      home,
      roadmap,
      opportunities,
      activity,
      profilePrivacy,
      opportunitySearch,
      opportunityDetail,
      skillMatch,
      applicationAssistant,
      applicationApproval,
      applicationTracking,
      missionDetail,
      missionApproval,
      approvalEdit,
      notifications,
      evidenceHistory,
      careerBridge,
      SkillBridgeRouteNames.orbit,
    };
    if (authService != null &&
        protectedRoutes.contains(settings.name) &&
        authService.currentUser == null) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => LoginScreen(authService: authService),
      );
    }
    final workflowStore =
        store ??
        (authService?.currentUser != null
            ? ProductWorkflowStore.connected(authService!.client)
            : ProductWorkflowStore.demo());
    final args = settings.arguments is ProductRouteArgs
        ? settings.arguments! as ProductRouteArgs
        : null;
    final Widget page = switch (settings.name) {
      SkillBridgeRouteNames.orbit
          when authService == null && settings.arguments is OrbitPage =>
        OrbitScreen(
          page: settings.arguments as OrbitPage,
          store: workflowStore,
        ),
      splash => const SplashScreen(),
      onboarding => OnboardingScreen(connected: authService != null),
      signup => SignUpScreen(authService: authService),
      login => LoginScreen(authService: authService),
      emailVerification => EmailVerificationScreen(
        authService: authService,
        email: settings.arguments as String?,
      ),
      profileSetup => ProfileSetupScreen(
        profileService: authService == null
            ? null
            : ProfileService(authService.client),
        evidenceReviewPage: authService == null
            ? null
            : ConnectedEvidenceReviewScreen(
                skillsService: SkillsService(authService.client),
                storageService: StorageService(authService.client),
              ),
      ),
      evidenceReview =>
        authService == null
            ? const InitialEvidenceReviewScreen()
            : ConnectedEvidenceReviewScreen(
                skillsService: SkillsService(authService.client),
                storageService: StorageService(authService.client),
              ),
      careerGoal => CareerGoalSelectionScreen(
        careerGoalService: authService == null
            ? null
            : CareerGoalService(authService.client),
      ),
      skillAnalysis => SkillAnalysisScreen(
        analysisService: authService == null
            ? null
            : SkillAnalysisService(authService.client),
      ),
      skillGap => SkillGapScreen(
        analysisService: authService == null
            ? null
            : SkillAnalysisService(authService.client),
      ),
      home =>
        authService == null
            ? const HomeScreen()
            : ConnectedHomeScreen(
                profileService: ProfileService(authService.client),
                goalService: CareerGoalService(authService.client),
                skillsService: SkillsService(authService.client),
                analysisService: SkillAnalysisService(authService.client),
              ),
      opportunities => OpportunitiesScreen(
        initialFilter: settings.arguments as String? ?? 'Semua',
        store: workflowStore,
        connected: authService != null,
      ),
      roadmap => RoadmapScreen(
        roadmapService: authService == null
            ? null
            : RoadmapService(authService.client),
      ),
      activity when authService != null => NotificationCenterScreen(
        notificationService: NotificationService(authService.client),
      ),
      activity => const ActivityCenterScreen(),
      profilePrivacy when authService != null => ConnectedProfile(
        auth: authService,
      ),
      profilePrivacy => const ProfilePrivacyScreen(),
      opportunitySearch => OpportunitySearchScreen(store: workflowStore),
      opportunityDetail when args?.opportunityId != null =>
        OpportunityDetailScreen(
          store: workflowStore,
          opportunityId: args!.opportunityId!,
        ),
      skillMatch when args?.opportunityId != null => SkillMatchingScreen(
        store: workflowStore,
        opportunityId: args!.opportunityId!,
      ),
      applicationAssistant when args?.opportunityId != null =>
        ApplicationAssistantScreen(
          store: workflowStore,
          opportunityId: args!.opportunityId!,
          applicationId: args.applicationId,
          storageService: authService == null
              ? null
              : StorageService(authService.client),
        ),
      applicationApproval
          when authService == null && args?.approvalId != null =>
        ApplicationApprovalScreen(
          store: workflowStore,
          approvalId: args!.approvalId!,
          applicationId: args.applicationId,
        ),
      applicationTracking => ApplicationTrackingScreen(store: workflowStore),
      missionDetail when authService != null => RoadmapScreen(
        roadmapService: RoadmapService(authService.client),
      ),
      missionApproval ||
      approvalEdit when authService != null => CareerBridgeScreen(
        store: workflowStore,
        agentService: CareerAgentService(authService.client),
      ),
      applicationApproval when authService != null => ApplicationTrackingScreen(
        store: workflowStore,
      ),
      missionDetail when args?.missionId != null => MissionDetailScreen(
        store: workflowStore,
        missionId: args!.missionId!,
      ),
      missionApproval
          when args?.missionId != null && args?.approvalId != null =>
        MissionApprovalScreen(
          store: workflowStore,
          approvalId: args!.approvalId!,
          missionId: args.missionId!,
        ),
      approvalEdit when args?.approvalId != null => ApprovalEditScreen(
        store: workflowStore,
        approvalId: args!.approvalId!,
        missionId: args.missionId,
      ),
      notifications => NotificationCenterScreen(
        notificationService: authService == null
            ? null
            : NotificationService(authService.client),
      ),
      evidenceHistory when authService != null => ConnectedEvidenceReviewScreen(
        skillsService: SkillsService(authService.client),
        storageService: StorageService(authService.client),
      ),
      evidenceHistory => const EvidenceHistoryScreen(),
      forgotPassword => ForgotPasswordScreen(authService: authService),
      recoveryCode => RecoveryCodeScreen(
        authService: authService,
        email: settings.arguments as String?,
      ),
      careerBridge => CareerBridgeScreen(
        store: workflowStore,
        agentService: authService == null
            ? null
            : CareerAgentService(authService.client),
      ),
      _ => const UnknownDestinationScreen(),
    };
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OrbitScope(
        notifier: authService == null
            ? OrbitSession.forStore(workflowStore)
            : null,
        child: page,
      ),
    );
  }
}

void _push(BuildContext context, String route) =>
    Navigator.of(context).pushNamed(route);

void _pushProduct(BuildContext context, String route, ProductRouteArgs args) =>
    Navigator.of(context).pushNamed(route, arguments: args);

void _replace(BuildContext context, String route, {Object? arguments}) =>
    Navigator.of(context).pushReplacementNamed(route, arguments: arguments);

class _Colors {
  static const paper = Color(0xFFF4F7FB);
  static const ink = Color(0xFF1D2A42);
  static const muted = Color(0xFF68768C);
  static const teal = Color(0xFF4168C8);
  static const indigo = Color(0xFF354F9F);
  static const mint = Color(0xFFDDECE8);
  static const paleMint = Color(0xFFEDF5F1);
  static const paleBlue = Color(0xFFECF1FA);
  static const cloud = Color(0xFFFFFFFF);
  static const line = Color(0xFFE2E8F0);
  static const gold = Color(0xFF936A35);
  static const red = Color(0xFFB33C4B);
}

class _Screen extends StatelessWidget {
  const _Screen({
    required this.child,
    this.header,
    this.back,
    this.footer,
    this.selectedTab,
    this.padding,
  });

  final Widget child;
  final String? header;
  final VoidCallback? back;
  final Widget? footer;
  final int? selectedTab;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final tab = selectedTab;
    final contentPadding =
        padding ??
        SbSpacing.pagePadding(
          context,
          top: SbSpacing.md,
          bottom: SbSpacing.xxl,
        );
    final bottomControl =
        tab == null || MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : OrbitNav(selected: tab);
    return Scaffold(
      backgroundColor: _Colors.paper,
      resizeToAvoidBottomInset: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8FAFD), Color(0xFFF0F4F9)],
          ),
        ),
        child: Column(
          children: [
            if (header case final title?)
              OrbitHeader(
                title,
                back: back,
                rank: tab != null,
                brand: title == "Akun",
              ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: contentPadding,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: child,
                  ),
                ),
              ),
            ),
            ?footer,
            ?bottomControl,
          ],
        ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text, {this.color = _Colors.teal});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      fontFamily: 'SourceSans3',
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 16 / 12,
      letterSpacing: 0,
      color: color,
    ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero(this.text, {this.dark = false, this.size = 28});
  final String text;
  final bool dark;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontSize: size,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      color: dark ? Colors.white : _Colors.ink,
    ),
  );
}

class _Body extends StatelessWidget {
  const _Body(this.text, {this.color = _Colors.muted, this.size = 14});
  final String text;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontFamily: 'SourceSans3',
      fontSize: size,
      height: 1.46,
      color: color,
    ),
  );
}

class _Surface extends StatelessWidget {
  const _Surface({
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(14),
  });
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      border: Border.all(
        color: color == Colors.white ? _Colors.line : Colors.transparent,
      ),
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [
        BoxShadow(
          color: Color(0x071D2A42),
          blurRadius: 24,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: child,
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton(
    this.label, {
    required this.onPressed,
    this.dark = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool dark;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        backgroundColor: dark ? _Colors.mint : _Colors.teal,
        foregroundColor: dark ? _Colors.ink : Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'SourceSans3',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.label,
    required this.onPressed,
    this.dark = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool dark;
  @override
  Widget build(BuildContext context) => Padding(
    padding: SbSpacing.pagePadding(
      context,
      top: SbSpacing.sm,
      bottom: SbSpacing.sm,
    ),
    child: _PrimaryButton(label, onPressed: onPressed, dark: dark),
  );
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    this.obscure = false,
    this.keyboardType,
  });
  final String label;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontFamily: 'SourceSans3',
          fontSize: 16,
          color: _Colors.ink,
        ),
      ),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,
        style: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 16,
          color: _Colors.ink,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _Colors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _Colors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _Colors.teal, width: 1.5),
          ),
        ),
      ),
    ],
  );
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _Colors.ink,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: SbSpacing.pagePadding(
                  context,
                  top: SbSpacing.xxl,
                  bottom: SbSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: constraints.maxHeight < 720 ? 28 : 76),
                    const _Eyebrow(
                      'Peta karier untuk talenta muda',
                      color: _Colors.mint,
                    ),
                    const SizedBox(height: 12),
                    const _Hero('SkillBridge AI', dark: true, size: 40),
                    const SizedBox(height: 4),
                    const Text(
                      'Kariermu, mulai di sini.',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 22,
                        fontStyle: FontStyle.italic,
                        color: _Colors.mint,
                      ),
                    ),
                    const SizedBox(height: 26),
                    const _ReadinessChart(dark: true),
                    const SizedBox(height: 20),
                    const _Body(
                      'Tingkatkan skill, susun roadmap, dan temukan peluang karier.',
                      color: Color(0xFFE1E6EF),
                      size: 15,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: SbSpacing.pagePadding(context, top: 0, bottom: SbSpacing.sm),
            child: _Footer(
              label: 'Mulai perjalanan',
              dark: true,
              onPressed: () => _push(context, SkillBridgeRoutes.onboarding),
            ),
          ),
        ],
      ),
    ),
  );
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, this.connected = false});
  final bool connected;
  @override
  Widget build(BuildContext context) => _Screen(
    header: 'Orientasi',
    back: () => _replace(context, SkillBridgeRoutes.splash),
    footer: Padding(
      padding: SbSpacing.pagePadding(
        context,
        top: SbSpacing.xs,
        bottom: SbSpacing.sm,
      ),
      child: _PrimaryButton(
        'Buat akun',
        onPressed: () => _push(context, SkillBridgeRoutes.signup),
      ),
    ),
    padding: SbSpacing.pagePadding(
      context,
      top: SbSpacing.md,
      bottom: SbSpacing.lg,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Eyebrow('01 / Orientasi'),
        const SizedBox(height: 8),
        const _Hero('Peta untuk\nlangkah pertamamu.'),
        const SizedBox(height: 8),
        const _Body(
          'Pilih target karier. Kiko bantu petakan skill dan pengalamanmu.',
        ),
        const SizedBox(height: 18),
        const _Surface(
          color: _Colors.ink,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Eyebrow('Dari potensi ke peluang', color: _Colors.mint),
              SizedBox(height: 8),
              _ReadinessChart(dark: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _OnboardingStep(
          number: '01',
          title: 'Petakan keterampilan',
          detail: 'Ceritakan satu proyek atau pengalamanmu.',
        ),
        const _OnboardingStep(
          number: '02',
          title: 'Bangun portofolio',
          detail: 'Latih yang masih kurang dan simpan hasilnya.',
        ),
        const _OnboardingStep(
          number: '03',
          title: 'Tinjau sebelum bertindak',
          detail: 'Ubah, tolak, atau setujui usulan Kiko sebelum dijalankan.',
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () => _push(context, SkillBridgeRoutes.login),
            child: const Text('Sudah punya akun? Masuk'),
          ),
        ),
        if (!connected)
          OutlinedButton.icon(
            onPressed: () => _replace(context, SkillBridgeRoutes.home),
            icon: const Icon(Icons.play_circle_outline),
            label: const Text('Demo Nadia · tanpa daftar'),
          ),
      ],
    ),
  );
}

class _OnboardingStep extends StatelessWidget {
  const _OnboardingStep({
    required this.number,
    required this.title,
    required this.detail,
  });
  final String number;
  final String title;
  final String detail;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'SourceSans3',
                  fontSize: 16,
                  color: _Colors.ink,
                ),
              ),
              Text(
                detail,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  color: _Colors.muted,
                ),
              ),
            ],
          ),
        ),
        Text(
          number,
          style: const TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 13,
            color: _Colors.teal,
          ),
        ),
      ],
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authService});
  final AuthService? authService;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = const LocalAuthRepository();
  final _email = TextEditingController(text: 'nadia.putri@example.com');
  final _password = TextEditingController(text: 'skillbridge');
  String? _error;
  bool _submitting = false;
  @override
  void initState() {
    super.initState();
    if (widget.authService != null) {
      _email.clear();
      _password.clear();
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_submitting) return;
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim()) ||
        _password.text.isEmpty) {
      setState(
        () => _error = _password.text.isEmpty && _email.text.contains('@')
            ? 'Isi kata sandimu.'
            : 'Masukkan alamat email yang valid.',
      );
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    String? error;
    try {
      if (widget.authService != null) {
        await widget.authService!.signIn(
          email: _email.text,
          password: _password.text,
        );
      } else {
        error = await _auth.signIn(
          email: _email.text,
          password: _password.text,
        );
      }
    } catch (exception) {
      error = widget.authService == null
          ? exception.toString()
          : AuthService.errorMessage(
              exception,
              'Login gagal. Periksa email, kata sandi, status verifikasi dan koneksi.',
            );
    }
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _error = error;
    });
    if (error == null) {
      if (widget.authService == null) {
        _replace(context, SkillBridgeRoutes.profileSetup);
      } else {
        Navigator.pushNamedAndRemoveUntil(
          context,
          SkillBridgeRoutes.home,
          (_) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => _Screen(
    header: 'Akun',
    back: () => _replace(context, SkillBridgeRoutes.signup),
    footer: _Footer(
      label: _submitting
          ? 'Memeriksa…'
          : (widget.authService == null ? 'Masuk ke demo' : 'Masuk'),
      onPressed: _submitting
          ? null
          : () {
              _signIn();
            },
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Eyebrow('02 / Akun'),
        const SizedBox(height: 8),
        const _Hero('Masuk kembali.'),
        const SizedBox(height: 8),
        const _Body('Lanjutkan perjalanan karier dari progres terakhir.'),
        const SizedBox(height: 20),
        _Field(
          label: 'Email',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        _Field(label: 'Kata sandi', controller: _password, obscure: true),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: const TextStyle(color: _Colors.red)),
        ],
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => _push(context, SkillBridgeRoutes.forgotPassword),
          style: OutlinedButton.styleFrom(
            backgroundColor: _Colors.paleBlue,
            side: BorderSide.none,
            alignment: Alignment.centerLeft,
            minimumSize: const Size.fromHeight(48),
          ),
          child: const Text('Lupa kata sandi?'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => _push(context, SkillBridgeRoutes.signup),
          style: OutlinedButton.styleFrom(
            backgroundColor: const Color(0xFFE7F0FF),
            foregroundColor: _Colors.indigo,
            side: BorderSide.none,
            minimumSize: const Size.fromHeight(48),
          ),
          child: const Text('Belum punya akun? Daftar'),
        ),
      ],
    ),
  );
}

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key, this.authService, this.email});
  final AuthService? authService;
  final String? email;
  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final _auth = const LocalAuthRepository();
  String? _error;
  bool _verifying = false;
  bool _resending = false;
  final _digits = List.generate(6, (i) => TextEditingController(text: ''));
  @override
  void initState() {
    super.initState();
    if (widget.authService == null) {
      for (var i = 0; i < _digits.length; i++) {
        _digits[i].text = '482915'[i];
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _digits) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Screen(
    header: 'Verifikasi email',
    back: () => _replace(context, SkillBridgeRoutes.signup),
    footer: _Footer(
      label: _verifying ? 'Memverifikasi…' : 'Verifikasi & lanjut',
      onPressed: _verifying || _resending
          ? null
          : () async {
              final code = _digits.map((item) => item.text).join().trim();
              if (widget.authService != null &&
                  widget.authService!.currentUser == null &&
                  !AuthService.validOtp(code)) {
                setState(
                  () => _error = 'Masukkan 8 angka dari email. Jika memakai tautan, masuk setelah verifikasi.',
                );
                return;
              }
              setState(() {
                _verifying = true;
                _error = null;
              });
              try {
                if (widget.authService != null) {
                  if (widget.authService!.currentUser == null) {
                    await widget.authService!.verifyEmailCode(
                      email: widget.email ?? '',
                      code: code,
                    );
                  }
                } else if (!_auth.verifyEmailCode(code)) {
                  setState(
                    () => _error = 'Kode demo tidak cocok. Coba 482915.',
                  );
                  return;
                }
                if (context.mounted) {
                  _replace(context, SkillBridgeRoutes.profileSetup);
                }
              } catch (_) {
                if (!mounted) return;
                setState(
                  () => _error = 'Kode tidak valid atau sudah kedaluwarsa. Periksa email lalu coba lagi.',
                );
              } finally {
                if (mounted) {
                  setState(() => _verifying = false);
                }
              }
            },
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Eyebrow('Akun / Verifikasi'),
        const SizedBox(height: 8),
        const _Hero('Verifikasi email.'),
        const SizedBox(height: 8),
        _Body(
          widget.authService == null
              ? 'Masukkan enam digit kode untuk melanjutkan simulasi pendaftaran.'
              : 'Buka tautan verifikasi atau masukkan kode 8 angka dari email yang dikirim ke ${widget.email ?? 'email Anda'}.',
        ),
        const SizedBox(height: 20),
        if (widget.authService == null)
          const _Surface(
            color: Color(0xFFF1F5FB),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Eyebrow('Kode demo untuk', color: _Colors.teal),
                SizedBox(height: 6),
                Text(
                  'nadia.pu***@example.com',
                  style: TextStyle(
                    fontFamily: 'SourceSans3',
                    fontSize: 16,
                    color: _Colors.ink,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        if (widget.authService != null)
          TextField(
            controller: _digits.first,
            maxLength: 8,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Kode verifikasi'),
          )
        else
          Row(
            children: [
              for (var i = 0; i < _digits.length; i++) ...[
                if (i > 0) const SizedBox(width: 7),
                Expanded(
                  child: TextField(
                    controller: _digits[i],
                    maxLength: 1,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'SourceSans3',
                      fontSize: 18,
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        if (widget.authService != null)
          TextButton(
            onPressed: () => _replace(context, SkillBridgeRoutes.login),
            child: const Text('Sudah membuka tautan? Masuk'),
          ),
        if (widget.authService != null)
          TextButton(
            onPressed: _resending || _verifying
                ? null
                : () async {
                    setState(() {
                      _error = null;
                      _resending = true;
                    });
                    try {
                      await widget.authService!.resendVerification(
                        widget.email ?? '',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Kode verifikasi dikirim ulang.'),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        setState(
                          () => _error = AuthService.errorMessage(
                            e,
                            'Kode belum dapat dikirim ulang. Tunggu sebentar lalu coba lagi.',
                          ),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _resending = false);
                    }
                  },
            child: Text(_resending ? 'Mengirim…' : 'Kirim ulang kode'),
          ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: const TextStyle(color: _Colors.red)),
        ],
        const SizedBox(height: 16),
        if (widget.authService == null)
          const _Surface(
            color: Color(0xFFFBF0D2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Eyebrow('Mode demo', color: _Colors.gold),
                SizedBox(height: 6),
                _Body(
                  'Kode contoh 482 915 berlaku untuk sesi ini. Tidak ada pesan yang dikirim.',
                  size: 15,
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class CareerGoalSelectionScreen extends StatefulWidget {
  const CareerGoalSelectionScreen({super.key, this.careerGoalService});
  final CareerGoalService? careerGoalService;
  @override
  State<CareerGoalSelectionScreen> createState() =>
      _CareerGoalSelectionScreenState();
}

class _CareerGoalSelectionScreenState extends State<CareerGoalSelectionScreen> {
  String _selected = 'Frontend Engineer';
  bool _saving = false;
  bool _loadingGoal = false;
  String? _error;
  String? _original;
  static const _domains = {
    'Frontend Engineer': 'Teknologi',
    'Perancang pembelajaran': 'Pendidikan',
    'Spesialis pemasaran digital': 'Bisnis',
    'Desainer grafis': 'Desain',
    'Edukator kesehatan': 'Kesehatan',
  };
  @override
  void initState() {
    super.initState();
    if (widget.careerGoalService != null) {
      _restoreGoal();
    }
  }

  Future<void> _restoreGoal() async {
    setState(() {
      _loadingGoal = true;
      _error = null;
    });
    try {
      final service = widget.careerGoalService!;
      final goals = await service.list();
      final current = goals.where((g) => g['is_active'] == true).firstOrNull;
      final profile = await ProfileService(service.client).getMine();
      if (!mounted) return;
      final domain = profile['privacy']?['domain'];
      _original = current?['title'];
      final matching = _domains.entries
          .where((e) => e.value == domain)
          .firstOrNull
          ?.key;
      final selection = _original ?? matching;
      if (selection != null && _requirements.containsKey(selection)) {
        _selected = selection;
      }
    } catch (e) {
      if (mounted) {
        _error = backendMessage(e);
      }
    } finally {
      if (mounted) {
        setState(() => _loadingGoal = false);
      }
    }
  }

  static const _roles = <(String, String)>[
    (
      'Frontend Engineer',
      'Teknologi · antarmuka web, JavaScript dan integrasi API.',
    ),
    (
      'Perancang pembelajaran',
      'Pendidikan · tujuan belajar, materi, aktivitas, dan asesmen.',
    ),
    (
      'Spesialis pemasaran digital',
      'Bisnis · riset audiens, kampanye, dan analisis hasil.',
    ),
  ];
  static const _requirements = <String, List<String>>{
    'Desainer grafis': ['Tipografi', 'Komposisi visual', 'Identitas merek'],
    'Edukator kesehatan': [
      'Komunikasi kesehatan',
      'Edukasi pasien',
      'Evaluasi pemahaman',
    ],
    'Frontend Engineer': [
      'HTML, CSS, JavaScript',
      'Antarmuka responsif',
      'Integrasi API',
      'Komunikasi tertulis',
    ],
    'Perancang pembelajaran': [
      'Perencanaan pembelajaran',
      'Materi pembelajaran',
      'Aktivitas dan asesmen',
    ],
    'Spesialis pemasaran digital': [
      'Riset audiens',
      'Kampanye pemasaran',
      'Analisis kampanye',
    ],
  };
  @override
  Widget build(BuildContext context) => _Screen(
    header: 'Tujuan karier',
    back: () => Navigator.maybePop(context),
    footer: _Footer(
      label: _saving
          ? 'Menyimpan…'
          : widget.careerGoalService != null
          ? 'Lanjut ke keterampilan'
          : 'Buka dasbor kesiapan',
      onPressed: _saving || _loadingGoal ? null : _saveGoal,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_loadingGoal)
          const WorkflowLoadingState(
            message: 'Memuat tujuan karier…',
            compact: true,
          ),
        if (_error != null) _InlineBackendError(_error!, onRetry: _restoreGoal),
        const _Eyebrow('04 / Target peran'),
        const SizedBox(height: 8),
        const _Hero('Pilih tujuan karier.'),
        const SizedBox(height: 8),
        const _Body('Pilih satu peran untuk memulai roadmap.', size: 14),
        const SizedBox(height: 16),
        Semantics(
          button: true,
          label:
              'Bidang dan peran terpilih: $_selected. Ubah bidang di profil.',
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _push(context, SkillBridgeRoutes.profileSetup),
            child: _Surface(
              color: _Colors.cloud,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Eyebrow('Bidang & peran    /    Ubah bidang'),
                  const SizedBox(height: 8),
                  Text(
                    _selected,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _Colors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _Body(
                    'Yang akan dibandingkan · ${_requirements[_selected]!.join(" · ")}',
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        for (final (role, details) in [
          ..._roles,
          if (widget.careerGoalService != null) ...[
            ('Desainer grafis', 'Tipografi, tata letak, dan identitas merek.'),
            ('Edukator kesehatan', 'Komunikasi, edukasi pasien, dan evaluasi.'),
          ],
        ].where((item) => item.$1 != _selected))
          Semantics(
            button: true,
            selected: _selected == role,
            label: '$role. $details',
            child: InkWell(
              onTap: () => setState(() => _selected = role),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: _Colors.line)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_domains[role]} · $role',
                      style: const TextStyle(
                        fontFamily: 'SourceSans3',
                        fontSize: 14,
                        height: 1.35,
                        color: _Colors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      details,
                      style: const TextStyle(
                        fontFamily: 'SourceSans3',
                        fontSize: 14,
                        height: 1.35,
                        color: _Colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 18),
        if (widget.careerGoalService == null)
          const _Surface(
            color: _Colors.cloud,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Eyebrow('Contoh bidang lain'),
                SizedBox(height: 6),
                _Body(
                  'Kamu bisa meninjau kembali bidangmu di profil.',
                  size: 14,
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Future<void> _saveGoal() async {
    if (widget.careerGoalService == null) {
      _replace(context, SkillBridgeRoutes.home);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_selected != _original) {
        await widget.careerGoalService!.saveActive(
          _selected,
          requiredSkills: _requirements[_selected] ?? const [],
        );
      }
      if (!mounted) return;
      _replace(context, SkillBridgeRoutes.evidenceReview);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Tujuan karier belum tersimpan. Periksa koneksi lalu coba lagi.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class SkillAnalysisScreen extends StatefulWidget {
  const SkillAnalysisScreen({super.key, this.analysisService});
  final SkillAnalysisService? analysisService;
  @override
  State<SkillAnalysisScreen> createState() => _SkillAnalysisScreenState();
}

class _SkillAnalysisScreenState extends State<SkillAnalysisScreen> {
  bool _details = false;
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _assessment;
  CareerReadiness? _ready;
  bool _analyzing = false;
  Future<void> _prepare() async {
    setState(() {
      _loading = true;
      _error = null;
      _ready = null;
    });
    try {
      _ready = await widget.analysisService!.readiness();
    } catch (e) {
      _error = backendMessage(e);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _assessmentLabel(Map item) {
    final name = '${item['skill_name']}';
    final saved = _ready?.skills
        .where(
          (s) =>
              '${s['skill_name']}'.trim().toLowerCase() ==
              name.trim().toLowerCase(),
        )
        .firstOrNull?['proficiency'];
    final estimate = item['level'];
    return [
      name,
      if (saved != null) 'Penilaianmu $saved/5',
      estimate == null
          ? 'Bukti belum cukup untuk dinilai'
          : 'Estimasi AI $estimate/5',
    ].join(' · ');
  }

  Widget _analysisAction() {
    if (_loading) {
      return _Footer(
        label: _analyzing ? 'Menganalisis…' : 'Memeriksa profil…',
        onPressed: null,
      );
    }
    if (_assessment != null) {
      return _Footer(
        label: 'Lihat kesenjangan keterampilan',
        onPressed: () => _replace(context, SkillBridgeRoutes.skillGap),
      );
    }
    if (_ready == null) return _Footer(label: 'Coba lagi', onPressed: _prepare);
    if (_ready!.goal == null || _ready!.skills.isEmpty) {
      final goal = _ready!.goal == null;
      return _Footer(
        label: goal ? 'Pilih tujuan karier' : 'Tambah keterampilan',
        onPressed: () => _replace(
          context,
          goal
              ? SkillBridgeRoutes.careerGoal
              : SkillBridgeRoutes.evidenceReview,
        ),
      );
    }
    return _Footer(
      label: _error == null ? 'Mulai analisis dengan Kiko' : 'Coba lagi',
      onPressed: _runAnalysis,
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.analysisService != null) _prepare();
  }

  Future<void> _runAnalysis() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _analyzing = true;
      final result = await widget.analysisService!.create(
        careerGoalId: _ready?.goal?['id'],
      );
      if (mounted) setState(() => _assessment = result);
    } catch (e) {
      if (mounted) {
        setState(() => _error = backendMessage(e));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => _Screen(
    header: 'Analisis keterampilan',
    back: () => _replace(context, SkillBridgeRoutes.home),
    selectedTab: 1,
    footer: widget.analysisService != null
        ? _analysisAction()
        : _Footer(
            label: 'Lihat kesenjangan keterampilan',
            onPressed: () => _push(context, SkillBridgeRoutes.skillGap),
          ),
    padding: SbSpacing.pagePadding(context, top: SbSpacing.md, bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.analysisService != null) ...[
          if (_loading)
            WorkflowLoadingState(
              message: _analyzing
                  ? 'Kiko sedang menganalisis skill…'
                  : 'Memeriksa profilmu…',
              compact: true,
            ),
          if (_error != null)
            Semantics(
              liveRegion: true,
              child: _Body(_error!, color: _Colors.red),
            ),
          if (!_loading && _assessment == null && _ready != null) ...[
            _Hero(
              _ready!.goal?['title'] ?? 'Apa pekerjaan incaranmu?',
              size: 26,
            ),
            if (_ready!.goal == null)
              const _Body(
                'Pilih tujuan untuk menentukan keterampilan yang perlu dibandingkan.',
              )
            else if (_ready!.skills.isEmpty)
              const _Body(
                'Tambahkan satu keterampilan atau pengalaman agar Kiko bisa menilai kebutuhan latihanmu.',
              )
            else ...[
              _Body(
                '${_ready!.skills.length} skill siap dibandingkan dengan kebutuhan peran.',
              ),
              const SizedBox(height: 12),
              _Surface(
                color: _Colors.paleBlue,
                child: _Body(
                  _ready!.skills
                      .take(8)
                      .map((s) => s['skill_name'])
                      .join(' · '),
                ),
              ),
              const SizedBox(height: 12),
              const _Body(
                'Analisis mengirim catatan skill ke layanan AI. File privat tidak ikut dikirim.',
                size: 14,
              ),
            ],
          ],
          if (!_loading)
            TextButton(
              onPressed: () =>
                  _replace(context, SkillBridgeRoutes.evidenceReview),
              child: const Text('Perbarui keterampilan dan bukti'),
            ),
          if (_assessment case final assessment?) ...[
            _Surface(
              color: _Colors.paleMint,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Eyebrow('Analisis profil tersimpan'),
                  const _Body(
                    'AI menilai bukti yang tersedia. Penilaianmu di profil tetap sama.',
                    size: 14,
                  ),
                  const SizedBox(height: 6),
                  _Body(
                    '${assessment['summary'] ?? 'Ringkasan analisis tersedia.'}',
                  ),
                  for (final item in (assessment['items'] as List? ?? const []))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${_assessmentLabel(item)}\n${item['feedback']}',
                        style: const TextStyle(
                          fontFamily: 'SourceSans3',
                          color: _Colors.ink,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ] else ...[
          const _Eyebrow('01 / Bukti contoh'),
          const SizedBox(height: 4),
          const _Hero('Modal yang sudah\nkamu punya.', size: 32),
          const SizedBox(height: 7),
          const _Body('Nadia Putri · Frontend Engineer', size: 15),
          const SizedBox(height: 14),
          const _Surface(
            color: _Colors.paleMint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Eyebrow('02 Des 2026 · Landing Kampus'),
                SizedBox(height: 5),
                _Body(
                  'HTML dan CSS membentuk landing page responsif. Ini contoh karya, bukan konfirmasi minat.',
                  size: 15,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _Surface(
            color: _Colors.paleBlue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Eyebrow(
                  '08 Des 2026 · Dashboard Kampus',
                  color: _Colors.indigo,
                ),
                const SizedBox(height: 5),
                const _Body(
                  'Filter JavaScript berjalan pada data statis; belum ada contoh koneksi API.',
                  size: 15,
                ),
                if (_details) ...[
                  const SizedBox(height: 8),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  const _Body(
                    'JavaScript mengubah filter pada data lokal. Belum ada request jaringan, autentikasi, atau integrasi API yang dapat ditinjau.',
                    size: 14,
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        if (widget.analysisService == null)
          OutlinedButton(
            onPressed: () => openOrbit(context, OrbitPage.levels),
            child: const Text('Lihat level keterampilan'),
          ),
        if (widget.analysisService == null)
          OutlinedButton(
            onPressed: () => setState(() => _details = !_details),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: _Colors.paleBlue,
              foregroundColor: _Colors.indigo,
              side: BorderSide.none,
            ),
            child: Text(
              _details
                  ? 'Tutup rincian JavaScript'
                  : 'Lihat rincian JavaScript',
            ),
          ),
      ],
    ),
  );
}

class _InlineBackendError extends StatelessWidget {
  const _InlineBackendError(this.message, {required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => _Surface(
    color: const Color(0xFFFFF0EF),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: const TextStyle(color: _Colors.red)),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Coba lagi'),
        ),
      ],
    ),
  );
}

class SkillGapScreen extends StatefulWidget {
  const SkillGapScreen({super.key, this.analysisService});
  final SkillAnalysisService? analysisService;
  @override
  State<SkillGapScreen> createState() => _SkillGapScreenState();
}

class _SkillGapScreenState extends State<SkillGapScreen> {
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _items = const [];
  @override
  void initState() {
    super.initState();
    if (widget.analysisService != null) _loadGap();
  }

  Widget _coverageOverview() {
    final supported = _items.where((item) => item['coverage'] == 'supported').length;
    final partial = _items.where((item) => item['coverage'] == 'partial').length;
    final missing = _items.where((item) => item['coverage'] == 'missing' || item['coverage'] == 'unknown').length;
    if (_items.isEmpty) return const SizedBox.shrink();

    Widget metric(String label, int value, Color color) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'SourceSans3',
              fontSize: 12,
              color: _Colors.muted,
            ),
          ),
        ],
      ),
    );

    return _Surface(
      color: _Colors.paleBlue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('RINGKASAN BUKTI'),
          const SizedBox(height: 10),
          Row(
            children: [
              metric('Didukung', supported, const Color(0xFF2F65C7)),
              metric('Sebagian', partial, const Color(0xFFC18731)),
              metric('Perlu bukti', missing, _Colors.muted),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 9,
              child: Row(
                children: [
                  if (supported > 0)
                    Expanded(
                      flex: supported,
                      child: Container(color: const Color(0xFF2F8A68)),
                    ),
                  if (partial > 0)
                    Expanded(
                      flex: partial,
                      child: Container(color: const Color(0xFFC18731)),
                    ),
                  if (missing > 0)
                    Expanded(
                      flex: missing,
                      child: Container(color: const Color(0xFFD8E0EC)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadGap() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = widget.analysisService!;
      final ready = await service.readiness();
      final history = await service.history();
      final assessment = history
          .where((a) => a['career_goal_id'] == ready.goal?['id'])
          .firstOrNull;
      _items = (assessment?['skill_assessment_items'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .toList();
      const order = ['missing', 'partial', 'unknown', 'supported'];
      _items.sort(
        (a, b) => order
            .indexOf(a['coverage'])
            .compareTo(order.indexOf(b['coverage'])),
      );
    } catch (e) {
      _error = backendMessage(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => _Screen(
    header: 'Kesenjangan keterampilan',
    back: () {
      if (widget.analysisService != null && Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        _replace(context, SkillBridgeRoutes.home);
      }
    },
    selectedTab: 1,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.analysisService != null) ...[
          if (_loading)
            const WorkflowLoadingState(message: 'Memuat skill gap…'),
          if (_error case final error?)
            _InlineBackendError(error, onRetry: _loadGap),
          if (!_loading && _items.isEmpty && _error == null)
            TextButton(
              onPressed: () => _push(context, SkillBridgeRoutes.skillAnalysis),
              child: const Text(
                "Belum ada hasil untuk tujuan ini. Siapkan analisis",
              ),
            ),
          if (_items.isNotEmpty) ...[
            const _Hero('Prioritas latihanmu.', size: 26),
            _coverageOverview(),
            const SizedBox(height: 8),
            const _Body('Bagian yang belum didukung muncul lebih dulu.', size: 13),
            TextButton(
              onPressed: () => _push(context, SkillBridgeRoutes.skillAnalysis),
              child: const Text('Perbarui analisis'),
            ),
          ],
          for (final item in _items)
            _MatchRow(
              title: '${item['skill_name'] ?? 'Keterampilan'}',
              status: switch (item['coverage']) {
                'supported' => 'COCOK',
                'partial' => 'SEBAGIAN',
                'missing' => 'BELUM ADA BUKTI',
                _ => 'PERLU TINJAUAN',
              },
              detail: [
                if ('${item['feedback'] ?? ''}'.trim().isNotEmpty)
                  '${item['feedback']}',
                if ((item['evidence'] as List? ?? const []).isNotEmpty)
                  (item['evidence'] as List).join(' · '),
              ].join(' · '),
            ),
        ] else ...[
          const _Eyebrow('02 / Analisis contoh'),
          const SizedBox(height: 8),
          const _Hero('Yang sudah kuat,\nyang perlu bukti.'),
          const SizedBox(height: 8),
          const _Body(
            'Perbandingan ini memakai dua artefak contoh dan kebutuhan peran Frontend Engineer.',
          ),
          const SizedBox(height: 16),
          const _MatchRow(
            title: 'Dasar HTML, CSS, JavaScript',
            status: 'COCOK',
            detail: 'Landing Kampus dan Dashboard Kampus menunjukkan penggunaan dasar.',
          ),
          const _MatchRow(
            title: 'Antarmuka responsif',
            status: 'SEBAGIAN',
            detail:
                'Landing Kampus menunjukkan layout; minat belum dikonfirmasi.',
          ),
          const _MatchRow(
            title: 'Integrasi API',
            status: 'BELUM ADA BUKTI',
            detail: 'Dashboard memakai data statis.',
          ),
          const SizedBox(height: 12),
          const _Surface(
            color: _Colors.paleBlue,
            child: _Body(
              'Ringkasan bukti · bukan prediksi diterima.',
              size: 15,
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (widget.analysisService == null || _items.isNotEmpty)
          _PrimaryButton(
            'Buka peta karier',
            onPressed: () => _replace(context, SkillBridgeRoutes.roadmap),
          ),
      ],
    ),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => _Screen(
    header: 'SkillBridge AI',
    selectedTab: 0,
    padding: SbSpacing.pagePadding(context, top: SbSpacing.md, bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Eyebrow('DASHBOARD · DATA CONTOH'),
        const SizedBox(height: 6),
        const _Hero('Tumbuh satu langkah\nsetiap hari.', size: 27),
        const SizedBox(height: 4),
        const _Body('Target · Frontend Engineer', size: 13),
        const SizedBox(height: 14),
        InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => openOrbit(context, OrbitPage.score),
          child: const _Surface(
            color: _Colors.ink,
            padding: EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Eyebrow(
                        'Sinyal kesiapan',
                        color: _Colors.mint,
                      ),
                    ),
                    _DemoPill(),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '50',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 42,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 5, bottom: 4),
                      child: Text(
                        '/ 100',
                        style: TextStyle(
                          fontFamily: 'SourceSans3',
                          fontSize: 15,
                          color: Color(0xFFD7E2F6),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14),
                _ReadinessChart(dark: true),
                SizedBox(height: 8),
                _ChartLabels(),
                SizedBox(height: 12),
                WorkflowJourneyProgress(
                  title: 'Tahap perjalanan',
                  subtitle: 'Progres contoh · 1 dari 4 tahap',
                  completed: 1,
                  steps: const ['Profil', 'Skill', 'Analisis', 'Roadmap'],
                  accent: Color(0xFFA9C7FF),
                ),
                SizedBox(height: 10),
                _Body(
                  'Contoh visual · bukan skor rekrutmen.',
                  color: Color(0xFFD7E2F6),
                  size: 12,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Surface(
                color: _Colors.paleBlue,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.route_rounded, color: _Colors.indigo, size: 20),
                    SizedBox(height: 8),
                    _Hero('1/4', size: 23),
                    _Body('Tahap selesai', size: 12),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Surface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.folder_copy_outlined, color: _Colors.indigo, size: 20),
                    SizedBox(height: 8),
                    _Hero('2', size: 23),
                    _Body('Proyek contoh', size: 12),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Surface(
                color: _Colors.paleBlue,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.bolt_rounded, color: _Colors.indigo, size: 20),
                    SizedBox(height: 8),
                    _Hero('45m', size: 23),
                    _Body('Fokus hari ini', size: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _push(context, SkillBridgeRoutes.careerBridge),
          child: _Surface(
            color: _Colors.paleBlue,
            child: Row(
              children: [
                SvgPicture.asset('assets/orbit/avatar.svg', width: 58),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Eyebrow('KIKO · SARAN HARI INI'),
                      SizedBox(height: 4),
                      _Hero('Latihan integrasi API', size: 17),
                      _Body('Lanjutkan misi 45 menit.', size: 13),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded, color: _Colors.indigo),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _PrimaryButton(
          'Lanjutkan roadmap',
          onPressed: () => _push(context, SkillBridgeRoutes.roadmap),
        ),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: () => _push(context, SkillBridgeRoutes.careerBridge),
          icon: const Icon(Icons.auto_awesome_rounded),
          label: const Text('Tanya Kiko'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: _Colors.indigo,
            side: const BorderSide(color: _Colors.line),
          ),
        ),
      ],
    ),
  );
}

class _DemoPill extends StatelessWidget {
  const _DemoPill();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0x22FFFFFF),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x33FFFFFF)),
    ),
    child: const Text(
      'SIMULASI',
      style: TextStyle(
        fontFamily: 'SourceSans3',
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: .7,
      ),
    ),
  );
}

class _ChartLabels extends StatelessWidget {
  const _ChartLabels();
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(
        child: Text(
          '02 Des · 33\nAwal',
          style: TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 12,
            color: _Colors.mint,
          ),
        ),
      ),
      Expanded(
        child: Text(
          '08 Des · 50\nKini',
          style: TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 12,
            color: _Colors.mint,
          ),
        ),
      ),
      Expanded(
        child: Text(
          'Target · 67\nBerikutnya',
          style: TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 12,
            color: _Colors.mint,
          ),
        ),
      ),
    ],
  );
}

class _ReadinessChart extends StatelessWidget {
  const _ReadinessChart({this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 116,
    width: double.infinity,
    child: CustomPaint(painter: _ReadinessPainter(dark: dark)),
  );
}

class _ReadinessPainter extends CustomPainter {
  const _ReadinessPainter({required this.dark});
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = dark ? const Color(0xFF314B78) : const Color(0xFFD1DEEF)
      ..strokeWidth = 1;
    for (var i = 1; i < 5; i++) {
      final y = size.height * i / 5;
      for (var x = 0.0; x < size.width; x += 7) {
        canvas.drawLine(
          Offset(x, y),
          Offset((x + 2).clamp(0, size.width), y),
          grid,
        );
      }
    }
    final points = [
      Offset(size.width * .06, size.height * .80),
      Offset(size.width * .33, size.height * .60),
      Offset(size.width * .60, size.height * .42),
      Offset(size.width * .94, size.height * .08),
    ];
    final solid = Paint()
      ..color = const Color(0xFFA9C7FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final path = Path()
      ..moveTo(points[0].dx, points[0].dy)
      ..quadraticBezierTo(
        points[1].dx * .7,
        points[1].dy + 7,
        points[1].dx,
        points[1].dy,
      )
      ..quadraticBezierTo(
        points[2].dx * .8,
        points[2].dy,
        points[2].dx,
        points[2].dy,
      );
    canvas.drawPath(path, solid);
    final dashed = Paint()
      ..color = const Color(0xFF8FB2F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final target = Path()
      ..moveTo(points[2].dx, points[2].dy)
      ..quadraticBezierTo(
        points[3].dx * .75,
        points[3].dy + 10,
        points[3].dx,
        points[3].dy,
      );
    _drawDashed(canvas, target, dashed);
    for (var i = 0; i < points.length; i++) {
      final paint = Paint()
        ..color = i == 3 ? const Color(0xFFFFBD4A) : const Color(0xFFA9C7FF);
      canvas.drawCircle(points[i], i == 2 ? 5 : 4, paint);
      if (i != 2) {
        final hole = Paint()..color = dark ? _Colors.ink : _Colors.paper;
        canvas.drawCircle(points[i], 2, hole);
      }
    }
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, (distance + 7).clamp(0, metric.length)),
          paint,
        );
        distance += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ReadinessPainter oldDelegate) =>
      oldDelegate.dark != dark;
}

class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key, this.roadmapService});
  final RoadmapService? roadmapService;
  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _roadmaps = const [];
  CareerReadiness? _ready;
  bool _generating = false;
  String? _savingId;
  String? _generationError;
  Widget _connectedAction() {
    final goal = _ready?.goal == null;
    final missing = goal || _ready!.skills.isEmpty;
    if (_loading || _generating) {
      return _Footer(
        label: _generating ? 'Kiko menyusun rencana…' : 'Memuat roadmap…',
        onPressed: null,
      );
    }
    if (_ready == null) return _Footer(label: 'Coba lagi', onPressed: _load);
    if (missing) {
      return _Footer(
        label: goal ? 'Pilih tujuan karier' : 'Tambah keterampilan',
        onPressed: () async {
          await Navigator.pushNamed(
            context,
            goal
                ? SkillBridgeRoutes.careerGoal
                : SkillBridgeRoutes.evidenceReview,
          );
          if (mounted) await _load();
        },
      );
    }
    return _Footer(label: 'Susun roadmap bersama Kiko', onPressed: _generate);
  }

  Future<void> _generate() async {
    if (_generating) return;
    setState(() {
      _generating = true;
      _generationError = null;
    });
    try {
      await widget.roadmapService!.requestGeneration(
        'Buat usulan roadmap untuk tujuan aktif saya berdasarkan keterampilan dan asesmen terbaru. Urutkan menurut prioritas. Beri latihan dan kriteria keberhasilan yang bisa diuji untuk setiap langkah.',
      );
      if (!mounted) return;
      await Navigator.pushNamed(context, SkillBridgeRoutes.careerBridge);
      if (mounted) await _load();
    } catch (e) {
      if (mounted) {
        setState(() => _generationError = backendMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _generating = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.roadmapService != null) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _roadmaps = await widget.roadmapService!.list();
      _ready = await widget.roadmapService!.readiness();
    } catch (_) {
      _error = 'Roadmap belum dapat dimuat. Coba lagi.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _progress(String id, bool completed) async {
    if (_savingId != null) return;
    setState(() => _savingId = id);
    try {
      await widget.roadmapService!.updateMilestone(
        id,
        completed ? 'completed' : 'in_progress',
      );
      if (!mounted) return;
      setState(() {
        for (final r in _roadmaps) {
          for (final m in r['roadmap_milestones'] as List) {
            if (m['id'] == id) {
              m['status'] = completed ? 'completed' : 'in_progress';
            }
          }
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            completed
                ? 'Langkah selesai. Progres tersimpan.'
                : 'Langkah dibuka kembali.',
          ),
          action: completed
              ? SnackBarAction(
                  label: 'Urungkan',
                  onPressed: () {
                    if (mounted) _progress(id, false);
                  },
                )
              : null,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(backendMessage(e)),
            action: SnackBarAction(
              label: 'Coba lagi',
              onPressed: () {
                if (mounted) _progress(id, completed);
              },
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _savingId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) => _Screen(
    header: 'Peta karier',
    back: widget.roadmapService == null
        ? () => _replace(context, SkillBridgeRoutes.skillGap)
        : () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              _replace(context, SkillBridgeRoutes.home);
            }
          },
    selectedTab: 1,
    footer: widget.roadmapService != null
        ? _connectedAction()
        : _Footer(
            label: 'Buka detail misi',
            onPressed: () => _pushProduct(
              context,
              SkillBridgeRouteNames.missionDetail,
              const ProductRouteArgs(missionId: 'mock-api-45'),
            ),
          ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: widget.roadmapService == null
          ? [
              const _Eyebrow('03 / Rencana contoh'),
              const SizedBox(height: 8),
              const _Hero('Peta kariermu.'),
              const SizedBox(height: 6),
              const _Body(
                'Frontend Engineer · 1 dari 4 tahap selesai',
                size: 15,
              ),
              const SizedBox(height: 18),
              const _RoadmapStage(
                index: 1,
                state: 'SELESAI',
                title: 'Fondasi web',
                detail: 'HTML, CSS, dan layout responsif.',
                color: _Colors.indigo,
              ),
              const _RoadmapStage(
                index: 2,
                state: 'AKTIF',
                title: 'Latihan integrasi API',
                detail: 'Perluas Dashboard Kampus dengan data mock.',
                color: _Colors.teal,
              ),
              const _RoadmapStage(
                index: 3,
                state: 'BERIKUTNYA',
                title: 'Siapkan portofolio',
                detail: 'Dokumentasikan hasil dan keterbatasan.',
                color: _Colors.gold,
              ),
              const _RoadmapStage(
                index: 4,
                state: 'TERJADWAL',
                title: 'Latihan melamar',
                detail: 'Siapkan CV dan surat pengantar.',
                color: _Colors.gold,
              ),
              const SizedBox(height: 8),
              const _Surface(
                color: _Colors.paleMint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Eyebrow('Fokus · 45 menit'),
                    SizedBox(height: 6),
                    _Body(
                      'Fokus hari ini · 45 menit. Tinjau usulan sebelum memulai.',
                      size: 15,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 9),
              OutlinedButton(
                onPressed: () => openOrbit(context, OrbitPage.rationale),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  backgroundColor: _Colors.paleBlue,
                  side: BorderSide.none,
                  foregroundColor: _Colors.indigo,
                ),
                child: const Text('Lihat alasan 4 misi'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _pushProduct(
                  context,
                  SkillBridgeRouteNames.missionDetail,
                  const ProductRouteArgs(missionId: 'mock-api-45'),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  backgroundColor: _Colors.paleMint,
                  side: BorderSide.none,
                  foregroundColor: _Colors.teal,
                ),
                child: const Text('Latihan integrasi API'),
              ),
            ]
          : [
              _Eyebrow(
                _roadmaps.isEmpty
                    ? 'Rencana belajar'
                    : 'Roadmap karier tersimpan',
              ),
              const SizedBox(height: 8),
              const _Hero('Peta kariermu.'),
              if (_loading) const WorkflowLoadingState(message: 'Memuat roadmap…'),
              if (_error case final error?)
                _InlineBackendError(error, onRetry: _load),
              if (_generationError != null)
                _InlineBackendError(_generationError!, onRetry: _generate),
              if (!_loading && _error == null)
                _Surface(
                  color: _Colors.paleBlue,
                  child: _Body(
                    _ready?.goal == null
                        ? 'Pilih pekerjaan incaranmu agar Kiko bisa menyusun latihan yang relevan.'
                        : _ready!.skills.isEmpty
                        ? 'Tambahkan keterampilan agar latihan sesuai pengalamanmu.'
                        : _generating
                        ? 'Kiko menyiapkan prioritas dan target latihan. Tunggu sampai usulan siap ditinjau.'
                        : 'Kiko menyusun latihan untuk ${_ready!.goal!['title']}. Tinjau usulannya sebelum menyimpan roadmap.',
                    size: 15,
                  ),
                ),
              for (final roadmap in _roadmaps) ...[
                const SizedBox(height: 10),
                _Surface(
                  color: _Colors.paleMint,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${roadmap['title']}',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 20,
                          color: _Colors.ink,
                        ),
                      ),
                      if ('${roadmap['summary'] ?? ''}'.isNotEmpty)
                        _Body('${roadmap['summary']}', size: 14),
                    ],
                  ),
                ),
                _RoadmapProgress(roadmap),
                for (final milestone
                    in (roadmap['roadmap_milestones'] as List? ?? const [])
                        .cast<Map<String, dynamic>>())
                  _Surface(
                    color: Colors.white,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Eyebrow(
                                milestone['status'] == 'completed'
                                    ? 'Selesai'
                                    : milestone['status'] == 'blocked'
                                    ? 'Terhambat'
                                    : milestone['status'] == 'in_progress'
                                    ? 'Sedang dilatih'
                                    : 'Langkah ${milestone['sequence']}',
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${milestone['title']}',
                                style: const TextStyle(
                                  fontFamily: 'SourceSans3',
                                  fontSize: 17,
                                  color: _Colors.ink,
                                ),
                              ),
                              _Body(
                                '${milestone['description'] ?? ''}',
                                size: 14,
                              ),
                            ],
                          ),
                        ),
                        if (_savingId == milestone['id'])
                          const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: _Colors.teal,
                            ),
                          )
                        else
                          IconButton(
                            tooltip: milestone['status'] == 'completed'
                                ? 'Buka kembali'
                                : 'Tandai selesai',
                            onPressed: _savingId != null
                                ? null
                                : () => _progress(
                                    milestone['id'],
                                    milestone['status'] != 'completed',
                                  ),
                            icon: Icon(
                              milestone['status'] == 'completed'
                                  ? Icons.check_circle
                                  : Icons.check_circle_outline,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
              if (_roadmaps.isNotEmpty)
                OutlinedButton(
                  onPressed: () async {
                    await Navigator.pushNamed(
                      context,
                      SkillBridgeRoutes.evidenceReview,
                    );
                    if (mounted) await _load();
                  },
                  child: const Text('Tambahkan bukti latihan'),
                ),
            ],
    ),
  );
}

class _RoadmapProgress extends StatelessWidget {
  const _RoadmapProgress(this.roadmap);
  final Map<String, dynamic> roadmap;
  @override
  Widget build(BuildContext context) {
    final steps = (roadmap['roadmap_milestones'] as List? ?? [])
        .whereType<Map>();
    if (steps.isEmpty) return const _Body('Belum ada langkah latihan.');
    final finished = steps.where((m) => m['status'] == 'completed').length;
    final next = steps.where((m) => m['status'] != 'completed').firstOrNull;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Eyebrow('$finished dari ${steps.length} selesai'),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: finished / steps.length),
          const SizedBox(height: 8),
          _Body(
            next == null
                ? 'Semua langkah selesai. Tambahkan bukti latihanmu.'
                : 'Berikutnya · ${next['title']}\nKetuk tanda centang setelah target tercapai.',
            size: 15,
          ),
        ],
      ),
    );
  }
}

class _RoadmapStage extends StatelessWidget {
  final int index;
  const _RoadmapStage({
    required this.index,
    required this.state,
    required this.title,
    required this.detail,
    required this.color,
  });
  final String state, title, detail;
  final Color color;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () {
      switch (index) {
        case 1:
          _push(context, SkillBridgeRoutes.skillAnalysis);
        case 2:
          _pushProduct(
            context,
            SkillBridgeRoutes.missionDetail,
            const ProductRouteArgs(missionId: 'mock-api-45'),
          );
        case 3:
          openOrbit(context, OrbitPage.portfolio);
        case 4:
          openOrbit(context, OrbitPage.choices);
      }
    },
    child: Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                SvgPicture.asset('assets/orbit/stage$index.svg', width: 24),
                Container(width: 1, height: 42, color: _Colors.line),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state,
                  style: TextStyle(
                    fontFamily: 'SourceSans3',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .7,
                    color: color,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'SourceSans3',
                    fontSize: 16,
                    color: _Colors.ink,
                  ),
                ),
                Text(
                  detail,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 15,
                    color: _Colors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class OpportunitiesScreen extends StatefulWidget {
  const OpportunitiesScreen({
    super.key,
    this.initialFilter = 'Semua',
    this.store,
    this.connected = false,
  });
  final String initialFilter;
  final ProductWorkflowStore? store;
  final bool connected;
  @override
  State<OpportunitiesScreen> createState() => _OpportunitiesScreenState();
}

class _OpportunitiesScreenState extends State<OpportunitiesScreen> {
  static const _filters = ['Semua', 'Magang', 'Penuh waktu'];
  bool _loading = false;
  String? _error;
  List<Opportunity> _results = const [];
  Set<String> _savedIds = {};
  @override
  void initState() {
    super.initState();
    if (widget.connected) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final type = switch (widget.initialFilter) {
        'Magang' => OpportunityType.internship,
        'Penuh waktu' => OpportunityType.fullTime,
        'Kontrak / proyek' => OpportunityType.contract,
        _ => null,
      };
      _results = await widget.store!.opportunities.search(
        OpportunityQuery(type: type),
      );
      _savedIds = await widget.store!.opportunities.savedOpportunityIds();
    } catch (_) {
      _error = 'Peluang belum dapat dimuat. Coba lagi.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.connected ? _buildConnected(context) : _buildDemo(context);

  Widget _buildConnected(BuildContext context) => _Screen(
    header: 'Peluang',
    selectedTab: 2,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Eyebrow('Peluang dipublikasikan'),
        const SizedBox(height: 6),
        const _Hero('Peluang karier.', size: 32),
        const SizedBox(height: 8),
        const _Body('Rekomendasi berdasarkan tujuan dan skill.', size: 14),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () async {
            await Navigator.pushNamed(
              context,
              SkillBridgeRouteNames.opportunitySearch,
            );
            if (mounted) await _load();
          },
          icon: const Icon(Icons.search),
          label: const Text('Cari, filter, dan lihat tersimpan'),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final filter in const [..._filters, 'Kontrak / proyek'])
              ChoiceChip(
                label: Text(filter),
                selected: widget.initialFilter == filter,
                selectedColor: _Colors.teal,
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: widget.initialFilter == filter
                      ? Colors.white
                      : _Colors.ink,
                ),
                onSelected: (_) => _replace(
                  context,
                  SkillBridgeRoutes.opportunities,
                  arguments: filter,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_loading) const WorkflowLoadingState(message: 'Memuat peluang…'),
        if (_error case final error?)
          _InlineBackendError(error, onRetry: _load),
        if (!_loading && _error == null && _results.isEmpty)
          _Surface(
            color: _Colors.paleBlue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Body(
                  widget.initialFilter == 'Semua'
                      ? 'Belum ada peluang yang diterbitkan. Lengkapi keterampilan sambil menunggu.'
                      : 'Belum ada hasil untuk jenis ini. Coba lihat semua peluang.',
                  size: 15,
                ),
                if (widget.initialFilter != 'Semua')
                  TextButton(
                    onPressed: () =>
                        _replace(context, SkillBridgeRoutes.opportunities),
                    child: const Text('Hapus filter'),
                  )
                else
                  Wrap(
                    children: [
                      TextButton(
                        onPressed: _load,
                        child: const Text('Muat ulang'),
                      ),
                      TextButton(
                        onPressed: () =>
                            _push(context, SkillBridgeRoutes.evidenceReview),
                        child: const Text('Lihat keterampilan'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        for (final opportunity in _results) ...[
          _Surface(
            color: _Colors.cloud,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Eyebrow(
                  '${opportunity.typeLabel} · ${opportunity.location} · ${opportunity.sourceLabel}',
                ),
                const SizedBox(height: 5),
                Text(
                  opportunity.title,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 20,
                    color: _Colors.ink,
                  ),
                ),
                Text(
                  opportunity.company,
                  style: const TextStyle(
                    fontFamily: 'SourceSans3',
                    fontSize: 15,
                    color: _Colors.muted,
                  ),
                ),
                const SizedBox(height: 6),
                _Body(opportunity.summary, size: 14),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          await Navigator.pushNamed(
                            context,
                            SkillBridgeRoutes.opportunityDetail,
                            arguments: ProductRouteArgs(
                              opportunityId: opportunity.id,
                            ),
                          );
                          if (mounted) await _load();
                        },
                        child: const Text('Lihat detail'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: _savedIds.contains(opportunity.id)
                          ? 'Hapus dari tersimpan'
                          : 'Simpan peluang',
                      onPressed: () async {
                        try {
                          final saved = await widget.store!.toggleSaved(
                            opportunity.id,
                          );
                          if (!mounted) return;
                          setState(() {
                            if (saved) {
                              _savedIds.add(opportunity.id);
                            } else {
                              _savedIds.remove(opportunity.id);
                            }
                          });
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  saved ? 'Peluang tersimpan.' : 'Peluang dihapus dari daftar tersimpan.',
                                ),
                              ),
                            );
                          }
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Peluang belum dapat disimpan.'),
                              ),
                            );
                          }
                        }
                      },
                      icon: Icon(
                        _savedIds.contains(opportunity.id)
                            ? Icons.bookmark
                            : Icons.bookmark_add_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );

  Widget _buildDemo(BuildContext context) => _Screen(
    header: 'Peluang',
    selectedTab: 2,
    padding: SbSpacing.pagePadding(context, top: SbSpacing.md, bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Eyebrow('Bursa peluang'),
        const SizedBox(height: 6),
        _Hero(
          widget.initialFilter == 'Penuh waktu'
              ? 'Peluang pertama.'
              : 'Peluang karier.',
          size: 32,
        ),
        const SizedBox(height: 5),
        _Body(
          widget.initialFilter == 'Penuh waktu'
              ? 'Belum ada listing untuk filter ini.'
              : 'Data contoh · bukan lowongan aktif.',
          size: 15,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final filter in _filters)
              ChoiceChip(
                label: Text(filter),
                selected: widget.initialFilter == filter,
                selectedColor: _Colors.teal,
                labelStyle: TextStyle(
                  fontFamily: 'SourceSans3',
                  fontSize: 14,
                  color: widget.initialFilter == filter
                      ? Colors.white
                      : _Colors.ink,
                ),
                showCheckmark: false,
                onSelected: (_) => _replace(
                  context,
                  SkillBridgeRoutes.opportunities,
                  arguments: filter,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () =>
              _push(context, SkillBridgeRouteNames.opportunitySearch),
          icon: const Icon(Icons.search),
          label: const Text('Cari & filter peluang'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
            foregroundColor: _Colors.teal,
            side: const BorderSide(color: _Colors.teal),
          ),
        ),
        const SizedBox(height: 10),
        if (widget.initialFilter == 'Penuh waktu') ...[
          const _Surface(
            color: Color(0xFFF1F5FB),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada hasil',
                  style: TextStyle(
                    fontFamily: 'SourceSans3',
                    fontSize: 16,
                    color: _Colors.teal,
                  ),
                ),
                SizedBox(height: 4),
                _Body('Pilih Magang untuk melihat lowongan Jadi-In.', size: 15),
              ],
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => _replace(
              context,
              SkillBridgeRoutes.opportunities,
              arguments: 'Magang',
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              backgroundColor: _Colors.paleBlue,
              foregroundColor: _Colors.indigo,
              side: BorderSide.none,
            ),
            child: const Text('Lihat lowongan magang'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () =>
                _push(context, SkillBridgeRouteNames.opportunitySearch),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              backgroundColor: const Color(0xFFF1F5FB),
              foregroundColor: _Colors.ink,
              side: BorderSide.none,
            ),
            child: const Text('Cek ulang (demo)'),
          ),
          const SizedBox(height: 8),
          const _Body(
            'Coba pilih Magang atau Semua untuk melihat peluang contoh.',
            size: 14,
          ),
        ] else ...[
          const _Surface(
            color: _Colors.ink,
            padding: EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Eyebrow(
                  'Jadi-In · PT Jalur Digital Indonesia',
                  color: _Colors.mint,
                ),
                SizedBox(height: 5),
                Text(
                  'Frontend Engineer — Internship',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 23,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3),
                _Body(
                  'Remote · Magang · Batas 31 Des 2026\nSnapshot contoh · verifikasi ke sumber resmi.',
                  color: Color(0xFFE1E6EF),
                  size: 14,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const _Eyebrow(
            'Alasan kecocokan keterampilan · 3 kriteria inti',
            color: _Colors.indigo,
          ),
          const SizedBox(height: 5),
          const _MatchRow(
            title: 'Dasar HTML, CSS, JavaScript',
            status: 'COCOK',
            detail: 'Landing Kampus · 02 Des; Dashboard Kampus · 08 Des.',
          ),
          const _MatchRow(
            title: 'Minat pada UI responsif',
            status: 'SEBAGIAN',
            detail:
                'Landing Kampus menunjukkan layout; minat belum dikonfirmasi.',
          ),
          _MatchRow(
            title: widget.initialFilter == 'Magang'
                ? 'Mau belajar API & frontend modern'
                : 'Integrasi API (bukti implementasi)',
            status: 'BELUM ADA BUKTI',
            detail: 'Dashboard Kampus · 08 Des memakai data statis; belum ada artefak implementasi API.',
          ),
          const SizedBox(height: 5),
          OutlinedButton(
            onPressed: () => _pushProduct(
              context,
              SkillBridgeRouteNames.skillMatch,
              const ProductRouteArgs(opportunityId: 'jadiin-frontend-intern'),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              backgroundColor: _Colors.paleMint,
              foregroundColor: _Colors.teal,
              side: BorderSide.none,
            ),
            child: const Text('Bandingkan kompetensi'),
          ),
          const SizedBox(height: 5),
          const _Body('Perbandingan kualitatif · bukan prediksi diterima.', size: 12),
          const SizedBox(height: 9),
          const _Eyebrow('Sumber pada frame Figma · tercatat 12 Des 2026'),
          const SizedBox(height: 4),
          InkWell(
            onTap: () => launchUrl(
              Uri.parse('https://jadiin.co.id/karir.html'),
              mode: LaunchMode.externalApplication,
            ),
            child: const Text(
              'https://jadiin.co.id/karir.html',
              style: TextStyle(
                fontFamily: 'SourceSans3',
                fontSize: 14,
                color: _Colors.indigo,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _MatchRow extends StatelessWidget {
  const _MatchRow({
    required this.title,
    required this.status,
    required this.detail,
  });
  final String title, status, detail;
  Color get _statusColor => status == 'COCOK'
      ? _Colors.teal
      : status == 'SEBAGIAN'
      ? _Colors.indigo
      : _Colors.red;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 7),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFF1F5FB),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 15,
                  color: _Colors.ink,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              status,
              style: TextStyle(
                fontFamily: 'SourceSans3',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _statusColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          detail,
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 14,
            height: 1.3,
            color: _Colors.muted,
          ),
        ),
      ],
    ),
  );
}

class ActivityCenterScreen extends StatefulWidget {
  const ActivityCenterScreen({super.key});
  @override
  State<ActivityCenterScreen> createState() => _ActivityCenterScreenState();
}

class _ActivityCenterScreenState extends State<ActivityCenterScreen> {
  bool _paused = false;
  bool _empty = false;

  @override
  Widget build(BuildContext context) => _Screen(
    header: 'Aktivitas',
    selectedTab: 4,
    padding: SbSpacing.pagePadding(context, top: SbSpacing.md, bottom: 18),
    footer: Padding(
      padding: SbSpacing.pagePadding(context, top: 6, bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: _PrimaryButton(
              'Tinjau persetujuan',
              onPressed: () => _pushProduct(
                context,
                SkillBridgeRouteNames.applicationApproval,
                const ProductRouteArgs(approvalId: 'application-save-draft'),
              ),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => _push(context, SkillBridgeRouteNames.evidenceHistory),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(92, 48),
              backgroundColor: _Colors.paleBlue,
              side: BorderSide.none,
              foregroundColor: _Colors.indigo,
            ),
            child: const Text('Riwayat bukti'),
          ),
        ],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: _Eyebrow('TIMELINE · MODE DEMO')),
            TextButton.icon(
              onPressed: () => _push(context, SkillBridgeRoutes.notifications),
              icon: const Icon(Icons.notifications_none_rounded, size: 18),
              label: const Text('Notifikasi'),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const _Hero('Progres terbaru.', size: 29),
        const SizedBox(height: 10),
        if (_empty)
          const _Surface(
            color: _Colors.paleBlue,
            child: Column(
              children: [
                Icon(Icons.hourglass_empty_rounded, size: 30, color: _Colors.indigo),
                SizedBox(height: 8),
                _Hero('Belum ada aktivitas', size: 18),
                _Body('Aktivitas baru akan muncul di sini.', size: 13),
              ],
            ),
          )
        else
          const _Surface(
            padding: EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ActivityEntry(time: '10.18', text: 'Profil dan bukti dibaca'),
                _ActivityEntry(time: '10.19', text: '2 proyek ditemukan'),
                _ActivityEntry(time: '10.20', text: '3 kebutuhan pekerjaan dipetakan'),
                _ActivityEntry(time: '10.21', text: 'Kesenjangan API terdeteksi'),
                _ActivityEntry(time: '10.22', text: 'Misi integrasi API disiapkan'),
                _ActivityEntry(time: '10.24', text: 'Menunggu persetujuanmu'),
              ],
            ),
          ),
        const SizedBox(height: 10),
        _Surface(
          color: _Colors.paleBlue,
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: _Colors.indigo),
              const SizedBox(width: 10),
              const Expanded(
                child: _Body(
                  'Simulasi lokal · bukan aktivitas AI langsung.',
                  size: 13,
                ),
              ),
              WorkflowStatus(
                _paused ? 'DIJEDA' : 'MENUNGGU',
                color: Colors.white,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _paused = !_paused),
                icon: Icon(_paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
                label: Text(_paused ? 'Lanjutkan' : 'Jeda Kiko'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pushProduct(
                  context,
                  SkillBridgeRouteNames.missionDetail,
                  const ProductRouteArgs(missionId: 'mock-api-45'),
                ),
                icon: const Icon(Icons.route_outlined),
                label: const Text('Lihat misi'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: () => setState(() => _empty = !_empty),
          child: Text(_empty ? 'Tampilkan timeline' : 'Lihat keadaan kosong'),
        ),
        OutlinedButton.icon(
          onPressed: () => _push(context, SkillBridgeRoutes.careerBridge),
          icon: const Icon(Icons.auto_awesome_rounded),
          label: const Text('Buka Kiko'),
        ),
      ],
    ),
  );
}

class _ActivityEntry extends StatelessWidget {
  const _ActivityEntry({required this.time, required this.text});
  final String time, text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 44,
          child: Text(
            time,
            style: const TextStyle(
              fontFamily: 'SourceSans3',
              fontSize: 13,
              color: _Colors.indigo,
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'SourceSans3',
              fontSize: 14,
              color: _Colors.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

class ProfilePrivacyScreen extends StatefulWidget {
  const ProfilePrivacyScreen({super.key});
  @override
  State<ProfilePrivacyScreen> createState() => _ProfilePrivacyScreenState();
}

class _ProfilePrivacyScreenState extends State<ProfilePrivacyScreen> {
  bool _consent = true;
  bool _paused = false;
  bool _cleared = false;

  @override
  Widget build(BuildContext context) => _Screen(
    header: 'Profil',
    selectedTab: 4,
    padding: SbSpacing.pagePadding(context, top: SbSpacing.md, bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Eyebrow('AKUN · MODE DEMO'),
        const SizedBox(height: 8),
        _Surface(
          color: _Colors.ink,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EDFF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 31,
                  color: _Colors.indigo,
                ),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Hero('Nadia Putri', dark: true, size: 20),
                    SizedBox(height: 3),
                    _Body(
                      'Sistem Informasi · Frontend UI',
                      size: 13,
                      color: Color(0xFFDCE6F8),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ubah tujuan karier',
                onPressed: () => _push(context, SkillBridgeRoutes.careerGoal),
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Surface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _Hero('2', size: 23),
                    _Body('Proyek contoh', size: 12),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Surface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _Hero('1/4', size: 23),
                    _Body('Roadmap', size: 12),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Surface(
                color: _Colors.paleBlue,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.shield_outlined, color: _Colors.indigo),
                    SizedBox(height: 4),
                    _Body('Privasi', size: 12),
                    _Body('Aktif', color: _Colors.indigo, size: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const _Eyebrow('PERJALANAN'),
        _Surface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _ProfileMenuItem(
                icon: Icons.flag_outlined,
                title: 'Tujuan karier',
                subtitle: 'Frontend Engineer',
                onTap: () => _push(context, SkillBridgeRoutes.careerGoal),
              ),
              const Divider(height: 1, indent: 56),
              _ProfileMenuItem(
                icon: Icons.folder_open_outlined,
                title: 'Keterampilan & bukti',
                subtitle: 'Kelola pengalaman dan proyek',
                onTap: () => _push(context, SkillBridgeRoutes.evidenceReview),
              ),
              const Divider(height: 1, indent: 56),
              _ProfileMenuItem(
                icon: Icons.history_rounded,
                title: 'Aktivitas',
                subtitle: 'Riwayat progres dan keputusan',
                onTap: () => _push(context, SkillBridgeRoutes.activity),
              ),
              if (OrbitScope.maybeOf(context) != null) ...[
                const Divider(height: 1, indent: 56),
                _ProfileMenuItem(
                  icon: Icons.work_outline_rounded,
                  title: 'Portofolio',
                  subtitle: 'Lihat hasil pekerjaanmu',
                  onTap: () => openOrbit(context, OrbitPage.portfolio),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _Eyebrow('KENDALI & PRIVASI'),
        _Surface(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Izin demo',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(_consent ? 'Aktif untuk sesi ini' : 'Dinonaktifkan'),
                value: _consent,
                onChanged: (value) => setState(() => _consent = value),
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Jeda aktivitas Kiko',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(_paused ? 'Dijeda' : 'Menunggu permintaan'),
                value: _paused,
                onChanged: (value) => setState(() => _paused = value),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _Surface(
          color: _Colors.paleBlue,
          child: Row(
            children: const [
              Icon(Icons.info_outline_rounded, color: _Colors.indigo),
              SizedBox(width: 10),
              Expanded(
                child: _Body(
                  'Mode demo memakai data contoh dan tidak mengirim tindakan ke layanan eksternal.',
                  size: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _confirmDemoReset,
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('Reset data demo'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: _Colors.red,
            side: const BorderSide(color: Color(0xFFE8C9CF)),
          ),
        ),
        if (_cleared)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: _Body('Data contoh sesi ini sudah direset.', size: 12),
          ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => _push(context, SkillBridgeRoutes.notifications),
          icon: const Icon(Icons.notifications_none_rounded),
          label: const Text('Notifikasi'),
        ),
      ],
    ),
  );

  Future<void> _confirmDemoReset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset data demo?'),
        content: const Text(
          'Hanya data contoh di layar yang direset. Data server dan akun tidak berubah.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset contoh'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      setState(() {
        OrbitScope.maybeOf(context)?.reset();
        _cleared = true;
        _consent = false;
        _paused = false;
      });
    }
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: _Colors.paleBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: _Colors.indigo, size: 20),
    ),
    title: Text(
      title,
      style: const TextStyle(
        fontFamily: 'SourceSans3',
        fontWeight: FontWeight.w700,
        color: _Colors.ink,
      ),
    ),
    subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}

class UnknownDestinationScreen extends StatelessWidget {
  const UnknownDestinationScreen({super.key});
  @override
  Widget build(BuildContext context) => const _Screen(
    child: Center(child: _Body('Tujuan ini belum tersedia di demo.')),
  );
}
