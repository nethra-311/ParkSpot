import 'package:flutter/material.dart';

import '../themes/app_colors.dart';

/// Semantic availability status used across parking cards, markers, and details.
enum ParkingStatus {
  available,
  limited,
  full,
  inactive;

  /// Derives status from free vs. total slots (<= 25% free is [limited]).
  static ParkingStatus fromCounts({
    required int availableSlots,
    required int totalSlots,
    bool isActive = true,
  }) {
    if (!isActive) return ParkingStatus.inactive;
    if (totalSlots <= 0 || availableSlots <= 0) return ParkingStatus.full;
    return (availableSlots / totalSlots) <= 0.25
        ? ParkingStatus.limited
        : ParkingStatus.available;
  }

  String get defaultLabel => switch (this) {
        ParkingStatus.available => 'Available',
        ParkingStatus.limited => 'Limited',
        ParkingStatus.full => 'Full',
        ParkingStatus.inactive => 'Inactive',
      };
}

/// Compact color-coded status badge synced with ParkSpot light and dark themes.
class SlotStatusChip extends StatelessWidget {
  const SlotStatusChip({
    super.key,
    required this.status,
    this.label,
    this.showDot = true,
    this.compact = false,
  });

  final ParkingStatus status;
  final String? label;
  final bool showDot;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ParkSpotColors.of(context);
    final colorScheme = theme.colorScheme;

    final (Color bg, Color fg, Color dot) = switch (status) {
      ParkingStatus.available => (
          colors.availableContainer,
          colors.onAvailableContainer,
          colors.available,
        ),
      ParkingStatus.limited => (
          colors.limitedContainer,
          colors.onLimitedContainer,
          colors.limited,
        ),
      ParkingStatus.full => (
          colors.fullContainer,
          colors.onFullContainer,
          colors.full,
        ),
      ParkingStatus.inactive => (
          colorScheme.surfaceContainerHighest,
          colorScheme.onSurfaceVariant,
          colorScheme.outline,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            StatusDot(color: dot, size: compact ? 7 : 8),
            const SizedBox(width: 6),
          ],
          Text(
            label ?? status.defaultLabel,
            style: (compact
                    ? theme.textTheme.labelSmall
                    : theme.textTheme.labelMedium)
                ?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Minimal circular status indicator dot.
class StatusDot extends StatelessWidget {
  const StatusDot({
    super.key,
    required this.color,
    this.size = 8,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
