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
        scaffoldBackgroundColor: const Color(0xFFF5F8FE),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF164ABA),
          surface: const Color(0xFFF5F8FE),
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
            fontSize: 16,
            height: 1.4,
          ),
          bodySmall: TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 14,
            height: 1.4,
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
