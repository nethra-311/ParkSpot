import 'package:flutter/material.dart';

import '../../config/app_constants.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/parking_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_indicator.dart';

/// Placeholder Availability Dashboard showcasing ParkSpot's reusable UI kit
/// in light and dark modes (full data wiring arrives in Milestones M2 & M4).
class AvailabilityDashboardScreen extends StatelessWidget {
  const AvailabilityDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      children: [
        const DemoDataBanner(compact: true),
        const SizedBox(height: AppConstants.spacingLG),
        const SectionHeader(
          title: 'Parking Locations',
          subtitle: 'Preview cards using placeholder demonstration data',
        ),
        const SizedBox(height: AppConstants.spacingMD),
        ParkingCard(
          name: 'Central Mall Basement Parking',
          area: 'City Center · Demo Preview',
          availableSlots: 18,
          totalSlots: 30,
          pricePerHour: 40,
          vehicleTypes: const ['Car', 'Bike', 'EV'],
          onTap: () => _showPreviewSnackBar(context, 'Central Mall'),
        ),
        const SizedBox(height: 12),
        ParkingCard(
          name: 'Metro Station Multi-Level',
          area: 'Transit Hub · Demo Preview',
          availableSlots: 4,
          totalSlots: 20,
          pricePerHour: 25,
          vehicleTypes: const ['Car', 'Bike'],
          onTap: () => _showPreviewSnackBar(context, 'Metro Station'),
        ),
        const SizedBox(height: 12),
        ParkingCard(
          name: 'General Hospital Visitor Lot',
          area: 'Medical District · Demo Preview',
          availableSlots: 0,
          totalSlots: 16,
          pricePerHour: 30,
          vehicleTypes: const ['Car'],
          onTap: () => _showPreviewSnackBar(context, 'General Hospital'),
        ),
        const SizedBox(height: AppConstants.spacingLG),
        const SectionHeader(
          title: 'Status & Action Components',
          subtitle: 'Coordinated light and dark theme preview',
        ),
        const SizedBox(height: 12),
        const Wrap(
          spacing: AppConstants.spacingSM,
          runSpacing: AppConstants.spacingSM,
          children: [
            SlotStatusChip(status: ParkingStatus.available),
            SlotStatusChip(status: ParkingStatus.limited),
            SlotStatusChip(status: ParkingStatus.full),
            SlotStatusChip(status: ParkingStatus.inactive),
          ],
        ),
        const SizedBox(height: AppConstants.spacingMD),
        Wrap(
          spacing: 12,
          runSpacing: AppConstants.spacingSM,
          children: [
            PrimaryActionButton(
              label: 'Reserve Slot',
              icon: Icons.event_available_outlined,
              onPressed: () =>
                  _showPreviewSnackBar(context, 'Booking flow (M4)'),
            ),
            SecondaryActionButton(
              label: 'View Details',
              icon: Icons.info_outline_rounded,
              onPressed: () =>
                  _showPreviewSnackBar(context, 'Location details (M3)'),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingMD),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(AppConstants.spacingMD),
            child: LoadingIndicator(
              compact: true,
              message: 'Reusable loading indicator ready for async data loads',
            ),
          ),
        ),
      ],
    );
  }

  void _showPreviewSnackBar(BuildContext context, String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$label — full screen arrives in later milestones.')),
      );
  }
}
