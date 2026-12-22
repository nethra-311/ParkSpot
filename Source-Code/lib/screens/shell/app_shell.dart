import 'package:flutter/material.dart';

import '../../config/app_constants.dart';
import '../../providers/parking_provider.dart';
import '../admin/admin_screen.dart';
import '../dashboard/availability_dashboard_screen.dart';
import '../history/booking_history_screen.dart';
import '../map/parking_map_screen.dart';

/// Metadata for a top-level ParkSpot navigation destination.
class _ShellDestination {
  const _ShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.title,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String title;
}

/// Primary Material 3 navigation shell with four sections:
/// Map, Availability, Bookings, and Admin.
///
/// Renders a bottom [NavigationBar] on compact viewports and a [NavigationRail]
/// on wide web/desktop viewports (`>= AppConstants.wideBreakpoint`).
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
    this.initialIndex = 0,
  });

  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const List<_ShellDestination> _destinations = [
    _ShellDestination(
      label: 'Map',
      icon: Icons.map_outlined,
      selectedIcon: Icons.map,
      title: 'ParkSpot Map',
    ),
    _ShellDestination(
      label: 'Availability',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      title: 'Availability',
    ),
    _ShellDestination(
      label: 'Bookings',
      icon: Icons.confirmation_number_outlined,
      selectedIcon: Icons.confirmation_number,
      title: 'Bookings',
    ),
    _ShellDestination(
      label: 'Admin',
      icon: Icons.admin_panel_settings_outlined,
      selectedIcon: Icons.admin_panel_settings,
      title: 'Admin',
    ),
  ];

  late int _selectedIndex;
  late final ParkingProvider _parkingProvider;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, _destinations.length - 1);
    _parkingProvider = ParkingProvider();
  }

  @override
  void dispose() {
    _parkingProvider.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >= AppConstants.wideBreakpoint;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = _destinations[_selectedIndex];

    final pages = <Widget>[
      ParkingMapScreen(
        parkingProvider: _parkingProvider,
        onOpenAvailability: () => _selectTab(1),
      ),
      AvailabilityDashboardScreen(
        parkingProvider: _parkingProvider,
      ),
      BookingHistoryScreen(onFindParking: () => _selectTab(1)),
      const AdminScreen(),
    ];

    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.maxContentWidth,
        ),
        child: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(current.title),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          const SizedBox(width: AppConstants.spacingSM),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectTab,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final dest in _destinations)
                      NavigationRailDestination(
                        icon: Icon(dest.icon),
                        selectedIcon: Icon(dest.selectedIcon),
                        label: Text(dest.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            )
          : content,
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              destinations: [
                for (final dest in _destinations)
                  NavigationDestination(
                    icon: Icon(dest.icon),
                    selectedIcon: Icon(dest.selectedIcon),
                    label: dest.label,
                  ),
              ],
            ),
    );
  }
}
