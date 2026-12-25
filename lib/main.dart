import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthState, AuthChangeEvent;
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'skillbridge_flow_screens.dart';
import 'features/shared/product_workflow_store.dart';
import 'features/backend/backend_config.dart';
import 'features/backend/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final backend = await BackendRuntime.initialize();
  if (!kIsWeb) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }
  runApp(SkillBridgeApp(backendRuntime: backend));
}

class SkillBridgeApp extends StatefulWidget {
  const SkillBridgeApp({super.key, this.backendRuntime});
  final BackendRuntime? backendRuntime;

  @override
  State<SkillBridgeApp> createState() => _SkillBridgeAppState();
}

class _SkillBridgeAppState extends State<SkillBridgeApp> {
  late final ProductWorkflowStore _demoStore = ProductWorkflowStore.demo();
  ProductWorkflowStore? _connectedStore;
  String? _connectedUserId;
  AuthService? get _authService => widget.backendRuntime?.client == null
      ? null
      : AuthService(widget.backendRuntime!.client!);

  final _navigator = GlobalKey<NavigatorState>();
  StreamSubscription<AuthState>? _events;
  @override
  void initState() {
    super.initState();
    _events = _authService?.onAuthStateChange.listen((change) {
      if (change.event == AuthChangeEvent.signedOut) {
        _navigator.currentState?.pushNamedAndRemoveUntil(
          SkillBridgeRoutes.login,
          (_) => false,
        );
      } else if (change.event == AuthChangeEvent.passwordRecovery) {
        _navigator.currentState?.pushNamedAndRemoveUntil(
          SkillBridgeRoutes.recoveryCode,
          (_) => false,
          arguments: change.session?.user.email,
        );
      }
    });
  }

  @override
  void dispose() {
    _events?.cancel();
    _demoStore.dispose();
    _connectedStore?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillBridge AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4168C8),
          surface: const Color(0xFFF4F7FB),
        ),
        fontFamily: 'SourceSans3',
        visualDensity: VisualDensity.standard,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 16,
            height: 1.4,
          ),
          bodyMedium: TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 15,
            height: 1.45,
          ),
          bodySmall: TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 13,
            height: 1.45,
          ),
          labelLarge: TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          labelMedium: TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          titleLarge: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 32,
            height: 1.2,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFCFDFE),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF4168C8), width: 1.5),
          ),
          hintStyle: const TextStyle(color: Color(0xFF8490A3)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 52),
            elevation: 0,
            backgroundColor: const Color(0xFF4168C8),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
            ),
            textStyle: const TextStyle(
              fontFamily: 'SourceSans3',
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            foregroundColor: const Color(0xFF354F9F),
            side: const BorderSide(color: Color(0xFFDCE4EE)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontFamily: 'SourceSans3',
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: Color(0xFF4168C8),
          linearTrackColor: Color(0xFFE4EAF1),
          circularTrackColor: Color(0xFFE4EAF1),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1D2A42),
          contentTextStyle: const TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 14,
            color: Colors.white,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFFE7ECF2),
          thickness: 1,
          space: 1,
        ),
      ),
      navigatorKey: _navigator,
      initialRoute: _authService?.currentUser != null
          ? SkillBridgeRoutes.home
          : SkillBridgeRoutes.splash,
      onGenerateRoute: (settings) => SkillBridgeRoutes.onGenerateRoute(
        settings,
        store: _storeForCurrentSession(),
        authService: _authService,
      ),
    );
  }

  ProductWorkflowStore _storeForCurrentSession() {
    final user = _authService?.currentUser;
    if (user == null) return _demoStore;
    if (_connectedUserId != user.id) {
      _connectedStore?.dispose();
      _connectedStore = ProductWorkflowStore.connected(_authService!.client);
      _connectedUserId = user.id;
    }
    return _connectedStore!;
  }
}
