import 'package:flutter/material.dart';

import '../../config/app_constants.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_indicator.dart';

/// Placeholder for the interactive OpenStreetMap view (Milestone M3).
class ParkingMapScreen extends StatelessWidget {
  const ParkingMapScreen({
    super.key,
    required this.onOpenAvailability,
  });

  final VoidCallback onOpenAvailability;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      children: [
        const DemoDataBanner(),
        const SizedBox(height: AppConstants.spacingLG),
        const SectionHeader(
          title: 'Parking Map',
          subtitle: 'Interactive OpenStreetMap view arrives in Milestone M3',
        ),
        const SizedBox(height: AppConstants.spacingMD),
        const Wrap(
          spacing: AppConstants.spacingSM,
          runSpacing: AppConstants.spacingSM,
          children: [
            SlotStatusChip(status: ParkingStatus.available, compact: true),
            SlotStatusChip(status: ParkingStatus.limited, compact: true),
            SlotStatusChip(status: ParkingStatus.full, compact: true),
          ],
        ),
        const SizedBox(height: AppConstants.spacingMD),
        Card(
          child: SizedBox(
            height: 360,
            child: EmptyState(
              icon: Icons.map_outlined,
              title: 'Map View Ready for Integration',
              subtitle:
                  'Nearby parking locations with availability-colored markers '
                  'will appear here using flutter_map and OpenStreetMap tiles.',
              actionLabel: 'Browse Availability',
              onAction: onOpenAvailability,
            ),
          ),
        ),
      ],
    );
  }
}
