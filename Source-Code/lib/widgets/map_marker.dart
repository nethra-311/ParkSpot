import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../themes/app_colors.dart';

/// Interactive availability-colored marker pin rendered on the OpenStreetMap view.
///
/// Uses both **distinct colors and icons** for `available`, `limited`, `full`,
/// and `inactive` states so availability remains clear even without relying on
/// color alone.
///
/// NOTE: Displayed slot counts represent **simulated demo availability**,
/// not real-time hardware sensor readings.
class ParkingMapMarker extends StatelessWidget {
  const ParkingMapMarker({
    super.key,
    required this.locationName,
    required this.availableSlots,
    required this.totalSlots,
    required this.isActive,
    required this.isSelected,
    required this.onTap,
  });

  final String locationName;
  final int availableSlots;
  final int totalSlots;
  final bool isActive;
  final bool isSelected;
  final VoidCallback onTap;

  /// Returns the distinct Material icon representing [status].
  static IconData iconForStatus(AvailabilityStatus status) => switch (status) {
        AvailabilityStatus.available => Icons.local_parking_rounded,
        AvailabilityStatus.limited => Icons.warning_amber_rounded,
        AvailabilityStatus.full => Icons.block_rounded,
        AvailabilityStatus.inactive => Icons.build_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ParkSpotColors.of(context);
    final colorScheme = theme.colorScheme;
    final status = AvailabilityStatus.fromCounts(
      availableSlots: availableSlots,
      totalSlots: totalSlots,
      isActive: isActive,
    );

    final Color fill = switch (status) {
      AvailabilityStatus.available => colors.available,
      AvailabilityStatus.limited => colors.limited,
      AvailabilityStatus.full => colors.full,
      AvailabilityStatus.inactive => colorScheme.outline,
    };

    final Color foreground =
        theme.brightness == Brightness.dark ? const Color(0xFF0E141B) : Colors.white;

    final String label = switch (status) {
      AvailabilityStatus.inactive => 'Off',
      AvailabilityStatus.full => '0',
      _ => '$availableSlots',
    };

    final String semanticsText = isActive
        ? '$locationName, $availableSlots of $totalSlots slots free '
            '(simulated demo data), ${status.label}'
        : '$locationName, inactive for maintenance (simulated demo data)';

    return Semantics(
      button: true,
      selected: isSelected,
      label: semanticsText,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: isSelected ? 1.2 : 1.0,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 42, minHeight: 34),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? colorScheme.onSurface
                        : Colors.white.withValues(alpha: 0.94),
                    width: isSelected ? 2.6 : 1.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isSelected ? 0.36 : 0.22,
                      ),
                      blurRadius: isSelected ? 12 : 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      iconForStatus(status),
                      size: 14,
                      color: foreground,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              CustomPaint(
                size: const Size(11, 6),
                painter: _PinPointerPainter(color: fill),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinPointerPainter extends CustomPainter {
  const _PinPointerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PinPointerPainter oldDelegate) =>
      oldDelegate.color != color;
}
