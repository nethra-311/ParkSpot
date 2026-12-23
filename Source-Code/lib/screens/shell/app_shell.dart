import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_constants.dart';
import '../../providers/booking_provider.dart';
import '../../providers/parking_provider.dart';
import '../admin/admin_screen.dart';
import '../dashboard/availability_dashboard_screen.dart';
import '../history/booking_history_screen.dart';
import '../map/parking_map_screen.dart';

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

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
    this.initialIndex = 0,
    this.showMapTiles = true,
  });

  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final int initialIndex;

  /// Test hook: disables real OSM network tile loading while keeping the map UI.
  final bool showMapTiles;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const List<_ShellDestination> _destinations = [
    _ShellDestination(label: 'Map', icon: Icons.map_outlined, selectedIcon: Icons.map, title: 'ParkSpot Map'),
    _ShellDestination(label: 'Availability', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard, title: 'Availability'),
    _ShellDestination(label: 'Bookings', icon: Icons.confirmation_number_outlined, selectedIcon: Icons.confirmation_number, title: 'Bookings'),
    _ShellDestination(label: 'Admin', icon: Icons.admin_panel_settings_outlined, selectedIcon: Icons.admin_panel_settings, title: 'Admin'),
  ];

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, _destinations.length - 1);
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= AppConstants.wideBreakpoint;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = _destinations[_selectedIndex];
    final parking = context.watch<ParkingProvider>();
    final bookings = context.watch<BookingProvider>();

    final pages = <Widget>[
      ParkingMapScreen(
        parkingProvider: parking,
        onOpenAvailability: () => _selectTab(1),
        showTileLayer: widget.showMapTiles,
      ),
      AvailabilityDashboardScreen(parkingProvider: parking),
      BookingHistoryScreen(onFindParking: () => _selectTab(1)),
      const AdminScreen(),
    ];

    final bodyContent = (parking.isLoading || bookings.isLoading)
        ? const Center(child: CircularProgressIndicator())
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
              child: IndexedStack(index: _selectedIndex, children: pages),
            ),
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(current.title),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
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
                Expanded(child: bodyContent),
              ],
            )
          : bodyContent,
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              destinations: [
                for (final dest in _destinations)
                  NavigationDestination(icon: Icon(dest.icon), selectedIcon: Icon(dest.selectedIcon), label: dest.label),
              ],
            ),
    );
  }
}
