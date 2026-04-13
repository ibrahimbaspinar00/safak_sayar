import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../services/app_state_service.dart';
import '../theme/app_theme_tokens.dart';
import '../widgets/ad_banner_widget.dart';
import 'home_view.dart';
import 'notes_view.dart';
import 'profile_view.dart';
import 'settings_view.dart';

class MainNavigationView extends StatefulWidget {
  const MainNavigationView({super.key, required this.appState});

  final AppStateService appState;

  @override
  State<MainNavigationView> createState() => _MainNavigationViewState();
}

class _MainNavigationViewState extends State<MainNavigationView> {
  int _selectedIndex = 0;

  void _goToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _buildNavigationBar(BuildContext context) {
    final tokens = context.appTokens;

    final navBar = NavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: _goToTab,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: NavigationStrings.home,
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: NavigationStrings.profile,
        ),
        NavigationDestination(
          icon: Icon(Icons.sticky_note_2_outlined),
          selectedIcon: Icon(Icons.sticky_note_2_rounded),
          label: NavigationStrings.notes,
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings_rounded),
          label: NavigationStrings.settings,
        ),
      ],
    );

    if (tokens.floatingNavigation) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: tokens.navigationBackground,
            borderRadius: tokens.navigationRadius,
            border: Border.all(color: tokens.navigationBorder, width: 1.1),
            boxShadow: [
              BoxShadow(
                color: tokens.navigationShadow.withValues(alpha: 0.2),
                blurRadius: tokens.navigationElevation,
                offset: const Offset(0, 12),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.38),
                blurRadius: 10,
                offset: const Offset(0, -1),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: tokens.navigationRadius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: navBar,
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: tokens.navigationBackground,
        border: Border(
          top: BorderSide(color: tokens.navigationBorder, width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: tokens.navigationShadow.withValues(alpha: 0.45),
            blurRadius: tokens.navigationElevation,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: navBar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigationBar = _buildNavigationBar(context);
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _AppStateTabHost(
            appState: widget.appState,
            isActive: _selectedIndex == 0,
            builder: (_) => HomeView(
              appState: widget.appState,
              onNavigateToProfile: () => _goToTab(1),
            ),
          ),
          _AppStateTabHost(
            appState: widget.appState,
            isActive: _selectedIndex == 1,
            builder: (_) => ProfileView(appState: widget.appState),
          ),
          _AppStateTabHost(
            appState: widget.appState,
            isActive: _selectedIndex == 2,
            builder: (_) => NotesView(appState: widget.appState),
          ),
          _AppStateTabHost(
            appState: widget.appState,
            isActive: _selectedIndex == 3,
            builder: (_) => SettingsView(appState: widget.appState),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [const AdBannerWidget(), navigationBar],
      ),
    );
  }
}

class _AppStateTabHost extends StatefulWidget {
  const _AppStateTabHost({
    required this.appState,
    required this.isActive,
    required this.builder,
  });

  final AppStateService appState;
  final bool isActive;
  final WidgetBuilder builder;

  @override
  State<_AppStateTabHost> createState() => _AppStateTabHostState();
}

class _AppStateTabHostState extends State<_AppStateTabHost> {
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _syncListenerWithVisibility();
  }

  @override
  void didUpdateWidget(covariant _AppStateTabHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.appState, widget.appState)) {
      _removeListener(oldWidget.appState);
      _isListening = false;
    }
    _syncListenerWithVisibility();
  }

  @override
  void dispose() {
    _removeListener(widget.appState);
    super.dispose();
  }

  void _syncListenerWithVisibility() {
    if (widget.isActive && !_isListening) {
      widget.appState.addListener(_handleAppStateChange);
      _isListening = true;
    } else if (!widget.isActive && _isListening) {
      _removeListener(widget.appState);
      _isListening = false;
    }
  }

  void _removeListener(AppStateService appState) {
    if (_isListening) {
      appState.removeListener(_handleAppStateChange);
    }
  }

  void _handleAppStateChange() {
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(child: widget.builder(context));
  }
}
