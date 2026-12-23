import 'package:flutter/material.dart';

import '../../config/app_constants.dart';
import '../../models/models.dart';
import '../../providers/parking_provider.dart';
import '../../themes/app_colors.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/parking_card.dart';
import '../../widgets/parking_search_filter_bar.dart';
import '../../widgets/section_header.dart';
import '../location/location_detail_screen.dart';

/// Availability Dashboard wired to the shared [ParkingProvider] so search and
/// filters stay synchronized with the Map tab.
///
/// NOTE: All availability figures and counts are **simulated demo data**,
/// not connected to live parking sensors.
class AvailabilityDashboardScreen extends StatefulWidget {
  const AvailabilityDashboardScreen({
    super.key,
    this.parkingProvider,
  });

  final ParkingProvider? parkingProvider;

  @override
  State<AvailabilityDashboardScreen> createState() =>
      _AvailabilityDashboardScreenState();
}

class _AvailabilityDashboardScreenState
    extends State<AvailabilityDashboardScreen> {
  ParkingProvider? _ownedProvider;

  ParkingProvider get _provider => widget.parkingProvider ?? _ownedProvider!;

  @override
  void initState() {
    super.initState();
    if (widget.parkingProvider == null) {
      _ownedProvider = ParkingProvider();
    }
  }

  @override
  void didUpdateWidget(covariant AvailabilityDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.parkingProvider != widget.parkingProvider) {
      if (widget.parkingProvider != null) {
        _ownedProvider?.dispose();
        _ownedProvider = null;
      } else {
        _ownedProvider ??= ParkingProvider();
      }
    }
  }

  @override
  void dispose() {
    _ownedProvider?.dispose();
    super.dispose();
  }

  void _openDetails(ParkingLocation location) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LocationDetailScreen(
          location: location,
          slots: _provider.slotsFor(location.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = _provider;
    final colors = ParkSpotColors.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final locations = provider.locations;
        final stats = provider.allStats;
        final results = provider.filteredLocations;
        final filters = provider.filters;
        final limitedSlots = locations
            .where((l) => l.availabilityStatus == AvailabilityStatus.limited)
            .fold<int>(0, (sum, l) => sum + l.availableSlots);
        final fullLocations = locations
            .where((l) => l.isActive && l.availableSlots <= 0)
            .length;

        return ListView(
          padding: const EdgeInsets.all(AppConstants.spacingMD),
          children: [
            const DemoDataBanner(
              compact: true,
              message:
                  'Simulated demo availability — not connected to live parking sensors.',
            ),
            const SizedBox(height: AppConstants.spacingMD),
            const SectionHeader(
              title: 'Overview',
              subtitle: 'Calculated from local simulated demo data',
            ),
            const SizedBox(height: AppConstants.spacingSM),
            Wrap(
              spacing: AppConstants.spacingSM,
              runSpacing: AppConstants.spacingSM,
              children: [
                _SummaryStatCard(label: 'Total Locations', value: '${stats.totalLocations}', icon: Icons.place_outlined, accent: colorScheme.primary),
                _SummaryStatCard(label: 'Total Slots', value: '${stats.totalSlots}', icon: Icons.grid_view_rounded, accent: colorScheme.secondary),
                _SummaryStatCard(label: 'Available Slots', value: '${stats.availableSlots}', icon: Icons.event_available_outlined, accent: colors.available),
                _SummaryStatCard(label: 'Limited Slots', value: '$limitedSlots', icon: Icons.warning_amber_rounded, accent: colors.limited),
                _SummaryStatCard(label: 'Occupied Slots', value: '${stats.occupiedSlots}', icon: Icons.local_parking_outlined, accent: colorScheme.tertiary),
                _SummaryStatCard(label: 'Full Locations', value: '$fullLocations', icon: Icons.block_outlined, accent: colors.full),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMD),
            ParkingSearchFilterBar(provider: provider),
            const SizedBox(height: AppConstants.spacingLG),
            SectionHeader(
              title: 'Parking Locations',
              subtitle: filters.hasActiveFilters
                  ? 'Showing ${results.length} of ${provider.locations.length} demo sites'
                  : '${results.length} demo locations (simulated availability)',
              actionLabel: filters.hasActiveFilters ? 'Reset' : null,
              onAction:
                  filters.hasActiveFilters ? provider.resetFilters : null,
            ),
            const SizedBox(height: AppConstants.spacingMD),
            if (results.isEmpty)
              Card(
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matching parking locations',
                  subtitle: filters.hasSearchQuery
                      ? 'No locations matched "${filters.trimmedQuery}" with the current filters. Try clearing your search or resetting filters.'
                      : 'No locations match the selected filter criteria. Reset filters to browse all demo parking sites.',
                  actionLabel: 'Reset Filters',
                  onAction: provider.resetFilters,
                ),
              )
            else
              for (var i = 0; i < results.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                ParkingCard(
                  name: results[i].name,
                  area:
                      '${results[i].area} • ${distanceKmFrom(results[i]).toStringAsFixed(1)} km • ${results[i].address}',
                  availableSlots: results[i].availableSlots,
                  totalSlots: results[i].totalSlots,
                  pricePerHour: results[i].pricePerHour,
                  vehicleTypes: results[i]
                      .vehicleTypes
                      .map((t) => t.label)
                      .toList(growable: false),
                  isActive: results[i].isActive,
                  onTap: () => _openDetails(results[i]),
                ),
              ],
          ],
        );
      },
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 170,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(height: 6),
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                label,
                style: theme.textTheme.labelSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
