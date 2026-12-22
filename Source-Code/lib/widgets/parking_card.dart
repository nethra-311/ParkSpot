import 'package:flutter/material.dart';

import '../config/app_constants.dart';
import 'status_indicator.dart';

/// Reusable Material 3 card summarizing a parking location, availability, and price.
///
/// Accepts plain primitive fields so it stays decoupled from models/repositories
/// and can be reused cleanly across the dashboard, map preview, and admin tabs.
class ParkingCard extends StatelessWidget {
  const ParkingCard({
    super.key,
    required this.name,
    required this.area,
    required this.availableSlots,
    required this.totalSlots,
    required this.pricePerHour,
    this.vehicleTypes = const <String>[],
    this.isActive = true,
    this.onTap,
    this.trailing,
  });

  final String name;
  final String area;
  final int availableSlots;
  final int totalSlots;
  final double pricePerHour;
  final List<String> vehicleTypes;
  final bool isActive;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final status = ParkingStatus.fromCounts(
      availableSlots: availableSlots,
      totalSlots: totalSlots,
      isActive: isActive,
    );
    final formattedPrice = pricePerHour % 1 == 0
        ? pricePerHour.toInt().toString()
        : pricePerHour.toStringAsFixed(2);

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isActive
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.local_parking_rounded,
                      color: isActive
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isActive
                                ? colorScheme.onSurface
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                area,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingSM),
                  trailing ??
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${AppConstants.currencySymbol}$formattedPrice',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.primary,
                            ),
                          ),
                          Text(
                            'per hour',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: AppConstants.spacingSM,
                runSpacing: AppConstants.spacingXS,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SlotStatusChip(
                    status: status,
                    label: isActive
                        ? '$availableSlots / $totalSlots free'
                        : 'Inactive',
                  ),
                  for (final type in vehicleTypes)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colorScheme.outlineVariant
                              .withValues(alpha: 0.6),
                        ),
                      ),
                      child: Text(
                        type,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
