import 'package:flutter/material.dart';

import '../../config/app_constants.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

/// Placeholder for upcoming and past reservations (Milestone M5).
class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({
    super.key,
    required this.onFindParking,
  });

  final VoidCallback onFindParking;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      children: [
        const DemoDataBanner(compact: true),
        const SizedBox(height: AppConstants.spacingLG),
        const SectionHeader(
          title: 'My Bookings',
          subtitle: 'Upcoming and past demo reservations will appear here',
        ),
        const SizedBox(height: AppConstants.spacingMD),
        Card(
          child: SizedBox(
            height: 340,
            child: EmptyState(
              icon: Icons.confirmation_number_outlined,
              title: 'No Bookings Yet',
              subtitle:
                  'Once slot booking is enabled in Milestone M4, your local '
                  'reservations and booking history will be listed here.',
              actionLabel: 'Explore Parking',
              onAction: onFindParking,
            ),
          ),
        ),
      ],
    );
  }
}
