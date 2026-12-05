import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tomathics_design_system/tomathics_design_system.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

/// Main scaffold with bottom navigation for authenticated routes
class MainScaffold extends StatefulWidget {
  const MainScaffold({
    required this.currentRoute,
    required this.onThemeToggle,
    required this.themeMode,
    required this.currentSession,
    required this.onSignOut,
    required this.child,
    super.key,
  });

  final String currentRoute;
  final VoidCallback onThemeToggle;
  final ThemeMode themeMode;
  final DemoSession? currentSession;
  final VoidCallback onSignOut;
  final Widget child;

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  static const List<_NavItem> _navItems = [
    _NavItem(
      label: 'Receitas',
      icon: Icons.menu_book_rounded,
      route: '/recipes',
    ),
    _NavItem(
      label: 'Execuções',
      icon: Icons.play_circle_rounded,
      route: '/executions',
    ),
    _NavItem(
      label: 'Perfil',
      icon: Icons.person_rounded,
      route: '/profile',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = _navItems.indexWhere(
      (item) => widget.currentRoute.startsWith(item.route),
    );
    if (_selectedIndex == -1) _selectedIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isWeb = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      body: isWeb ? _buildWebLayout(context, colors) : _buildMobileLayout(context, colors),
    );
  }

  Widget _buildMobileLayout(BuildContext context, ColorScheme colors) {
    return Scaffold(
      appBar: _buildAppBar(context, colors),
      body: widget.child,
      bottomNavigationBar: _buildBottomNav(colors),
    );
  }

  Widget _buildWebLayout(BuildContext context, ColorScheme colors) {
    return Row(
      children: [
        NavigationRail(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onNavTap,
          labelType: NavigationRailLabelType.all,
          leading: _buildRailHeader(colors),
          trailing: _buildRailTrailing(colors),
          destinations: _navItems
              .map(
                (item) => NavigationRailDestination(
                  icon: Icon(item.icon),
                  label: Text(item.label),
                ),
              )
              .toList(),
        ),
        const VerticalDivider(thickness: 1, width: 1),
        Expanded(
          child: Scaffold(
            appBar: _buildAppBar(context, colors),
            body: widget.child,
          ),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ColorScheme colors) {
    final session = widget.currentSession;
    return AppBar(
      title: const Text('Tomathics'),
      centerTitle: false,
      actions: [
        IconButton(
          tooltip: 'Alternar tema',
          icon: Icon(
            widget.themeMode == ThemeMode.dark
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
          ),
          onPressed: widget.onThemeToggle,
        ),
        if (session != null) ...[
          Padding(
            padding: const EdgeInsets.only(right: TomathicsSpacing.md),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: colors.primaryContainer,
              child: Text(
                session.displayName.isNotEmpty ? session.displayName[0].toUpperCase() : '?',
                style: TomathicsTypography.labelMedium.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person_outline_rounded, size: 20, color: colors.onSurface),
                    const SizedBox(width: TomathicsSpacing.sm),
                    const Text('Perfil'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined, size: 20, color: colors.onSurface),
                    const SizedBox(width: TomathicsSpacing.sm),
                    const Text('Configurações'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'signout',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded, size: 20, color: colors.error),
                    const SizedBox(width: TomathicsSpacing.sm),
                    Text('Sair', style: TextStyle(color: colors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildRailHeader(ColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TomathicsSpacing.lg),
      child: Column(
        children: [
          Icon(
            TomathicsIcons.nodes.flow,
            size: 32,
            color: colors.primary,
          ),
          const SizedBox(height: TomathicsSpacing.sm),
          Text(
            'Tomathics',
            style: TomathicsTypography.titleMedium.copyWith(
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRailTrailing(ColorScheme colors) {
    final session = widget.currentSession;
    return Padding(
      padding: const EdgeInsets.all(TomathicsSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (session != null) ...[
            CircleAvatar(
              radius: 20,
              backgroundColor: colors.primaryContainer,
              child: Text(
                session.displayName.isNotEmpty ? session.displayName[0].toUpperCase() : '?',
                style: TomathicsTypography.titleMedium.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: TomathicsSpacing.xs),
            Text(
              session.displayName,
              style: TomathicsTypography.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: TomathicsSpacing.lg),
          IconButton(
            tooltip: 'Alternar tema',
            icon: Icon(
              widget.themeMode == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: widget.onThemeToggle,
          ),
          IconButton(
            tooltip: 'Sair',
            icon: Icon(Icons.logout_rounded, color: colors.error),
            onPressed: widget.onSignOut,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(ColorScheme colors) {
    return NavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: _onNavTap,
      destinations: _navItems
          .map(
            (item) => NavigationDestination(
              icon: Icon(item.icon),
              label: item.label,
            ),
          )
          .toList(),
    );
  }

  void _onNavTap(int index) {
    if (index == _selectedIndex) return;

    setState(() => _selectedIndex = index);
    context.go(_navItems[index].route);
  }

  void _handleMenuAction(String value) {
    switch (value) {
      case 'signout':
        widget.onSignOut();
        break;
      case 'profile':
        context.go('/profile');
        break;
      case 'settings':
        context.go('/profile');
        break;
    }
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;
}