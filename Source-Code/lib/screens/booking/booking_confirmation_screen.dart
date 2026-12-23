import 'package:flutter/material.dart';

import '../../config/app_constants.dart';
import '../../models/models.dart';
import '../../widgets/demo_data_banner.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key, required this.booking});

  final Booking booking;

  String _fmt(DateTime dt) {
    final d = '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';
    final t = '${(dt.hour % 12 == 0 ? 12 : dt.hour % 12).toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'PM' : 'AM'}';
    return '$d $t';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Confirmed')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(AppConstants.spacingMD),
            children: [
              const DemoDataBanner(compact: true, message: 'Demo confirmation only. This reservation is stored locally on this device.'),
              const SizedBox(height: AppConstants.spacingLG),
              Icon(Icons.check_circle_rounded, color: Colors.green.shade600, size: 72),
              const SizedBox(height: AppConstants.spacingSM),
              Text('Booking Confirmed', textAlign: TextAlign.center, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppConstants.spacingMD),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingMD),
                  child: Column(
                    children: [
                      _row(context, 'Booking ID', booking.id),
                      _row(context, 'Location', booking.locationName),
                      _row(context, 'Slot', booking.slotLabel),
                      _row(context, 'Vehicle', '${booking.vehicleNumber} (${booking.vehicleType.label})'),
                      _row(context, 'Name', booking.userName),
                      _row(context, 'Start', _fmt(booking.startTime)),
                      _row(context, 'End', _fmt(booking.endTime)),
                      _row(context, 'Estimated charge', '${AppConstants.currencySymbol}${booking.totalCharge.toStringAsFixed(0)}'),
                      _row(context, 'Status', booking.status.label),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingLG),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                icon: const Icon(Icons.home_outlined),
                label: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
