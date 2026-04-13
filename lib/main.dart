import 'package:flutter/material.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'config/admob_config.dart';
import 'config/app_metadata.dart';
import 'config/app_strings.dart';
import 'firebase_options.dart';
import 'services/app_state_service.dart';
import 'services/auth_service.dart';
import 'services/cloud_sync_service.dart';
import 'theme/app_theme.dart';
import 'theme/app_theme_tokens.dart';
import 'views/main_navigation_view.dart';
import 'widgets/app_logo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseReady = await _initializeFirebaseSafely();
  await _initializeMobileAdsSafely();
  runApp(SafakSayarApp(firebaseEnabled: firebaseReady));
}

Future<bool> _initializeFirebaseSafely() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return true;
  } catch (error, stackTrace) {
    assert(() {
      debugPrint('Firebase initialization failed: $error\n$stackTrace');
      return true;
    }());
    return false;
  }
}

Future<void> _initializeMobileAdsSafely() async {
  if (!AdMobConfig.shouldLoadAdsOnAndroid) {
    return;
  }

  try {
    await MobileAds.instance.initialize();
  } catch (error, stackTrace) {
    assert(() {
      debugPrint('Mobile ads initialization failed: $error\n$stackTrace');
      return true;
    }());
  }
}

class SafakSayarApp extends StatefulWidget {
  const SafakSayarApp({super.key, this.firebaseEnabled = false});

  final bool firebaseEnabled;

  @override
  State<SafakSayarApp> createState() => _SafakSayarAppState();
}

class _SafakSayarAppState extends State<SafakSayarApp> {
  late final AppStateService _appState;
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late final MainNavigationView _mainNavigationView;
  late ThemeMode _themeMode;
  late bool _isLoading;
  late bool _showRecoveryView;
  late final List<NavigatorObserver> _navigatorObservers;
  String? _recoveryMessage;
  String? _lastShownError;

  @override
  void initState() {
    super.initState();
    _appState = AppStateService(
      authService: widget.firebaseEnabled
          ? FirebaseAuthService()
          : NoopAuthService(),
      cloudSyncService: widget.firebaseEnabled
          ? FirebaseCloudSyncService()
          : const NoopCloudSyncService(),
    );
    _mainNavigationView = MainNavigationView(appState: _appState);
    _themeMode = _appState.themeMode;
    _isLoading = _appState.isLoading;
    _showRecoveryView = _shouldShowRecoveryView();
    _recoveryMessage = _showRecoveryView ? _appState.errorMessage : null;
    _navigatorObservers = _buildNavigatorObservers();
    _appState.addListener(_handleAppStateChanged);
    _appState.initialize();
  }

  List<NavigatorObserver> _buildNavigatorObservers() {
    if (!widget.firebaseEnabled) {
      return const <NavigatorObserver>[];
    }

    try {
      return <NavigatorObserver>[
        FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ];
    } catch (error, stackTrace) {
      assert(() {
        debugPrint(
          'Firebase analytics observer init failed: $error\n$stackTrace',
        );
        return true;
      }());
      return const <NavigatorObserver>[];
    }
  }

  @override
  void dispose() {
    _appState.removeListener(_handleAppStateChanged);
    _appState.dispose();
    super.dispose();
  }

  void _handleAppStateChanged() {
    if (!mounted) {
      return;
    }

    final nextThemeMode = _appState.themeMode;
    final nextIsLoading = _appState.isLoading;
    final nextShowRecoveryView = _shouldShowRecoveryView();
    final nextRecoveryMessage = nextShowRecoveryView
        ? _appState.errorMessage
        : null;

    var needsRebuild = false;
    if (_themeMode != nextThemeMode) {
      _themeMode = nextThemeMode;
      needsRebuild = true;
    }
    if (_isLoading != nextIsLoading) {
      _isLoading = nextIsLoading;
      needsRebuild = true;
    }
    if (_showRecoveryView != nextShowRecoveryView) {
      _showRecoveryView = nextShowRecoveryView;
      needsRebuild = true;
    }
    if (_recoveryMessage != nextRecoveryMessage) {
      _recoveryMessage = nextRecoveryMessage;
      needsRebuild = true;
    }

    if (_appState.errorMessage == null) {
      _lastShownError = null;
    }

    _maybeShowNonBlockingError(
      message: _appState.errorMessage,
      showRecoveryView: nextShowRecoveryView,
    );

    if (needsRebuild) {
      setState(() {});
    }
  }

  bool _shouldShowRecoveryView() {
    return _appState.errorMessage != null &&
        _appState.profile == null &&
        _appState.notes.isEmpty;
  }

  void _maybeShowNonBlockingError({
    required String? message,
    required bool showRecoveryView,
  }) {
    if (message == null || showRecoveryView || message == _lastShownError) {
      return;
    }
    _lastShownError = message;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _messengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppMetadata.appName,
      scaffoldMessengerKey: _messengerKey,
      navigatorObservers: _navigatorObservers,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: _isLoading
          ? const _AppLoadingView()
          : _showRecoveryView && _recoveryMessage != null
          ? _AppRecoveryView(
              message: _recoveryMessage!,
              onRetry: _appState.initialize,
              onContinue: () => _appState.clearError(),
            )
          : _mainNavigationView,
    );
  }
}

class _AppLoadingView extends StatelessWidget {
  const _AppLoadingView();

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: tokens.pageBackground),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLogo(size: 68, padding: 10),
              const SizedBox(height: 14),
              CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation(tokens.progressValue),
                backgroundColor: tokens.progressTrack,
              ),
              const SizedBox(height: 14),
              Text(
                '${AppMetadata.appName} ${MainStrings.loadingSuffix}',
                style: textTheme.titleMedium?.copyWith(
                  color: tokens.headerTitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppRecoveryView extends StatelessWidget {
  const _AppRecoveryView({
    required this.message,
    required this.onRetry,
    required this.onContinue,
  });

  final String message;
  final Future<void> Function() onRetry;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: tokens.pageBackground),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  MainStrings.recoveryTitle,
                  style: textTheme.headlineSmall?.copyWith(
                    color: tokens.headerTitle,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(message, style: textTheme.bodyLarge),
                const Spacer(),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text(CommonStrings.retry),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: onContinue,
                  child: const Text(CommonStrings.continueWithEmptyData),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
