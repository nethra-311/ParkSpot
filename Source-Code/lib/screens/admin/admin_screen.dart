import 'package:flutter/material.dart';

import '../../config/app_constants.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

/// Placeholder for the demo Admin interface (Milestone M6).
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      children: const [
        DemoDataBanner(
          message:
              'Demo Admin role (no login required). Changes will update local '
              'demonstration locations and simulated slot availability.',
        ),
        SizedBox(height: AppConstants.spacingLG),
        SectionHeader(
          title: 'Manage Locations',
          subtitle: 'Add/edit locations, prices, and availability in Milestone M6',
        ),
        SizedBox(height: AppConstants.spacingMD),
        Card(
          child: SizedBox(
            height: 340,
            child: EmptyState(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Admin Console Placeholder',
              subtitle:
                  'Location management forms, slot availability toggles, and '
                  'hourly rate updates will be implemented here in Milestone M6.',
            ),
          ),
        ),
      ],
    );
  }
}
