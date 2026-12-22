import 'package:flutter/material.dart';

import '../../config/app_constants.dart';
import '../../data/demo_parking_data.dart';
import '../../models/models.dart';
import '../../themes/app_colors.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_indicator.dart';

/// Detailed view for a single [ParkingLocation], showing simulated slot
/// inventory, charges, amenities, and a booking entry button.
///
/// NOTE: All slot counts and bay states shown here are **simulated demo data**,
/// not live sensor feeds.
class LocationDetailScreen extends StatelessWidget {
  const LocationDetailScreen({
    super.key,
    required this.location,
    this.slots,
    this.onBookSlot,
  });

  final ParkingLocation location;
  final List<ParkingSlot>? slots;
  final void Function(ParkingSlot? selectedSlot)? onBookSlot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = ParkSpotColors.of(context);
    final status = location.availabilityStatus;
    final slotList = slots ??
        DemoParkingData.buildSlots(locations: [location])
            .where((s) => s.locationId == location.id)
            .toList(growable: false);

    final statusColor = switch (status) {
      AvailabilityStatus.available => colors.available,
      AvailabilityStatus.limited => colors.limited,
      AvailabilityStatus.full => colors.full,
      AvailabilityStatus.inactive => colorScheme.outline,
    };

    final formattedPrice = location.pricePerHour % 1 == 0
        ? location.pricePerHour.toInt().toString()
        : location.pricePerHour.toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(
        title: Text(location.name),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.all(AppConstants.spacingMD),
            children: [
              const DemoDataBanner(
                compact: true,
                message:
                    'Simulated demo availability — not connected to live parking sensors.',
              ),
              const SizedBox(height: AppConstants.spacingMD),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingMD),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              location.area,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          SlotStatusChip(
                            status: _toWidgetStatus(status),
                            label: status.label,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        location.name,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        location.address,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${location.latitude.toStringAsFixed(4)}, '
                        '${location.longitude.toStringAsFixed(4)}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppConstants.spacingMD),
                      Row(
                        children: [
                          _MetricTile(
                            label: 'Available',
                            value: location.isActive
                                ? '${location.availableSlots}'
                                : '—',
                            accent: statusColor,
                          ),
                          const SizedBox(width: 8),
                          _MetricTile(
                            label: 'Total Slots',
                            value: '${location.totalSlots}',
                            accent: colorScheme.onSurface,
                          ),
                          const SizedBox(width: 8),
                          _MetricTile(
                            label: 'Charge / hr',
                            value: '${AppConstants.currencySymbol}$formattedPrice',
                            accent: colorScheme.primary,
                          ),
                        ],
                      ),
                      if (location.isActive && location.totalSlots > 0) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: location.occupancyRate,
                            minHeight: 8,
                            color: statusColor,
                            backgroundColor:
                                colorScheme.surfaceContainerHighest,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${location.occupiedSlots} occupied · '
                          '${location.availableSlots} free (simulated)',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (location.amenities.isNotEmpty) ...[
                const SizedBox(height: AppConstants.spacingLG),
                const SectionHeader(title: 'Amenities & Vehicle Types'),
                const SizedBox(height: AppConstants.spacingSM),
                Wrap(
                  spacing: AppConstants.spacingSM,
                  runSpacing: AppConstants.spacingSM,
                  children: [
                    for (final type in location.vehicleTypes)
                      Chip(
                        avatar: Icon(_vehicleIcon(type), size: 16),
                        label: Text(type.label),
                      ),
                    for (final amenity in location.amenities)
                      Chip(label: Text(amenity)),
                  ],
                ),
              ],
              const SizedBox(height: AppConstants.spacingLG),
              SectionHeader(
                title: 'Parking Bays',
                subtitle: 'Simulated slot status (${slotList.length} bays)',
              ),
              const SizedBox(height: AppConstants.spacingSM),
              Wrap(
                spacing: AppConstants.spacingSM,
                runSpacing: AppConstants.spacingSM,
                children: [
                  for (final slot in slotList)
                    _SlotTile(
                      slot: slot,
                      onTap: slot.isAvailable && location.isActive
                          ? () => _handleBook(context, slot)
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 88),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppConstants.spacingMD),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: PrimaryActionButton(
                label: location.hasAvailableSlots
                    ? 'Book a Slot · ${AppConstants.currencySymbol}$formattedPrice/hr'
                    : (location.isActive ? 'Currently Full' : 'Unavailable'),
                icon: location.hasAvailableSlots
                    ? Icons.event_available_outlined
                    : Icons.block_rounded,
                expand: true,
                onPressed: location.hasAvailableSlots
                    ? () => _handleBook(context, null)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleBook(BuildContext context, ParkingSlot? slot) {
    if (onBookSlot != null) {
      onBookSlot!(slot);
      return;
    }
    final slotText = slot != null ? ' bay ${slot.label}' : '';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Demo booking for ${location.name}$slotText arrives in Milestone M4.',
          ),
        ),
      );
  }

  ParkingStatus _toWidgetStatus(AvailabilityStatus status) => switch (status) {
        AvailabilityStatus.available => ParkingStatus.available,
        AvailabilityStatus.limited => ParkingStatus.limited,
        AvailabilityStatus.full => ParkingStatus.full,
        AvailabilityStatus.inactive => ParkingStatus.inactive,
      };

  IconData _vehicleIcon(VehicleType type) => switch (type) {
        VehicleType.car => Icons.directions_car_outlined,
        VehicleType.bike => Icons.two_wheeler_outlined,
        VehicleType.ev => Icons.ev_station_outlined,
      };
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.slot,
    this.onTap,
  });

  final ParkingSlot slot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ParkSpotColors.of(context);
    final bg = slot.isAvailable
        ? colors.availableContainer
        : colors.fullContainer.withValues(alpha: 0.7);
    final fg = slot.isAvailable
        ? colors.onAvailableContainer
        : colors.onFullContainer;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 82,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              slot.label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              slot.type.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: fg.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
