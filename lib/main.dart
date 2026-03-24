import 'package:flutter/material.dart';

import 'services/app_state_service.dart';
import 'theme/app_theme.dart';
import 'theme/app_theme_tokens.dart';
import 'views/main_navigation_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SafakSayarApp());
}

class SafakSayarApp extends StatefulWidget {
  const SafakSayarApp({super.key});

  @override
  State<SafakSayarApp> createState() => _SafakSayarAppState();
}

class _SafakSayarAppState extends State<SafakSayarApp> {
  final AppStateService _appState = AppStateService();

  @override
  void initState() {
    super.initState();
    _appState.initialize();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appState,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SafakSayar',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: _appState.isLoading
              ? const _AppLoadingView()
              : MainNavigationView(appState: _appState),
        );
      },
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
              CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation(tokens.progressValue),
                backgroundColor: tokens.progressTrack,
              ),
              const SizedBox(height: 14),
              Text(
                'SafakSayar hazirlaniyor...',
                style: textTheme.titleMedium?.copyWith(color: tokens.headerTitle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
