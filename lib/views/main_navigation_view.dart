import 'package:flutter/material.dart';

import '../services/app_state_service.dart';
import '../theme/app_theme_tokens.dart';
import 'home_view.dart';
import 'notes_view.dart';
import 'profile_view.dart';
import 'settings_view.dart';

class MainNavigationView extends StatefulWidget {
  const MainNavigationView({
    super.key,
    required this.appState,
  });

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
          label: 'Ana Sayfa',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Bilgilerim',
        ),
        NavigationDestination(
          icon: Icon(Icons.sticky_note_2_outlined),
          selectedIcon: Icon(Icons.sticky_note_2_rounded),
          label: 'Notlar',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings_rounded),
          label: 'Ayarlar',
        ),
      ],
    );

    if (tokens.floatingNavigation) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: tokens.navigationBackground,
            borderRadius: tokens.navigationRadius,
            border: Border.all(color: tokens.navigationBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: tokens.navigationShadow.withValues(alpha: 0.28),
                blurRadius: tokens.navigationElevation,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: tokens.navigationRadius,
            child: navBar,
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
    final pages = <Widget>[
      HomeView(
        appState: widget.appState,
        onNavigateToProfile: () => _goToTab(1),
      ),
      ProfileView(appState: widget.appState),
      NotesView(appState: widget.appState),
      SettingsView(appState: widget.appState),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: _buildNavigationBar(context),
    );
  }
}
