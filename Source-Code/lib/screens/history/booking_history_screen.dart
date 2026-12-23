import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_constants.dart';
import '../../models/models.dart';
import '../../providers/booking_provider.dart';
import '../../providers/parking_provider.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key, required this.onFindParking});

  final VoidCallback onFindParking;

  String _fmt(DateTime dt) {
    final d = '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';
    final t = '${(dt.hour % 12 == 0 ? 12 : dt.hour % 12).toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'PM' : 'AM'}';
    return '$d $t';
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final upcoming = bookingProvider.upcomingBookings;
    final past = bookingProvider.pastBookings;

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppConstants.spacingMD, AppConstants.spacingMD, AppConstants.spacingMD, 0),
            child: Column(
              children: const [
                DemoDataBanner(compact: true, message: 'Bookings are demo reservations stored locally on this device.'),
                SizedBox(height: AppConstants.spacingSM),
              ],
            ),
          ),
          const TabBar(tabs: [Tab(text: 'Upcoming'), Tab(text: 'Past')]),
          Expanded(
            child: TabBarView(
              children: [
                _BookingList(
                  bookings: upcoming,
                  emptyTitle: 'No upcoming bookings',
                  emptySubtitle: 'Confirmed demo bookings will appear here. You can cancel an upcoming booking from its details.',
                  onFindParking: onFindParking,
                  fmt: _fmt,
                  isUpcoming: true,
                ),
                _BookingList(
                  bookings: past,
                  emptyTitle: 'No past bookings',
                  emptySubtitle: 'Completed or cancelled demo bookings will appear here.',
                  onFindParking: onFindParking,
                  fmt: _fmt,
                  isUpcoming: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.bookings,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onFindParking,
    required this.fmt,
    required this.isUpcoming,
  });
  final List<Booking> bookings;
  final String emptyTitle;
  final String emptySubtitle;
  final VoidCallback onFindParking;
  final String Function(DateTime) fmt;
  final bool isUpcoming;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppConstants.spacingMD),
        children: [
          const SizedBox(height: AppConstants.spacingLG),
          Card(
            child: SizedBox(
              height: 300,
              child: EmptyState(
                icon: Icons.confirmation_number_outlined,
                title: emptyTitle,
                subtitle: emptySubtitle,
                actionLabel: 'Find Parking',
                onAction: onFindParking,
              ),
            ),
          ),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      itemCount: bookings.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == 0) {
          return SectionHeader(title: isUpcoming ? 'Upcoming / Active' : 'Past / Cancelled', subtitle: '${bookings.length} booking(s)');
        }
        final b = bookings[index - 1];
        final status = b.effectiveStatus();
        final color = switch (status) {
          BookingStatus.confirmed => Colors.green,
          BookingStatus.completed => Colors.blueGrey,
          BookingStatus.cancelled => Colors.red,
        };
        return Card(
          child: ListTile(
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookingDetailScreen(bookingId: b.id))),
            leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.15), child: Icon(Icons.local_parking, color: color)),
            title: Text(b.locationName, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('Slot ${b.slotLabel} • ${fmt(b.startTime)}\n${b.vehicleNumber} • ${AppConstants.currencySymbol}${b.totalCharge.toStringAsFixed(0)}'),
            isThreeLine: true,
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                  child: Text(status.label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 4),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        );
      },
    );
  }
}

class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key, required this.bookingId});
  final String bookingId;

  String _fmt(DateTime dt) {
    final d = '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';
    final t = '${(dt.hour % 12 == 0 ? 12 : dt.hour % 12).toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'PM' : 'AM'}';
    return '$d $t';
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final booking = bookingProvider.byId(bookingId);
    if (booking == null) {
      return Scaffold(appBar: AppBar(title: const Text('Booking Details')), body: const Center(child: Text('Booking not found.')));
    }
    final status = booking.effectiveStatus();
    final canCancel = status == BookingStatus.confirmed && booking.endTime.isAfter(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Details')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingMD),
        children: [
          const DemoDataBanner(compact: true),
          const SizedBox(height: AppConstants.spacingMD),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingMD),
              child: Column(children: [
                _row(context, 'Booking ID', booking.id),
                _row(context, 'Status', status.label),
                _row(context, 'Location', booking.locationName),
                _row(context, 'Slot', booking.slotLabel),
                _row(context, 'Vehicle', '${booking.vehicleNumber} (${booking.vehicleType.label})'),
                _row(context, 'Name', booking.userName),
                _row(context, 'Start', _fmt(booking.startTime)),
                _row(context, 'End', _fmt(booking.endTime)),
                _row(context, 'Estimated charge', '${AppConstants.currencySymbol}${booking.totalCharge.toStringAsFixed(0)}'),
                _row(context, 'Source', booking.isSimulatedDemo ? 'Simulated demo (local)' : 'Local'),
                if (booking.cancelledAt != null) _row(context, 'Cancelled at', _fmt(booking.cancelledAt!)),
              ]),
            ),
          ),
          const SizedBox(height: AppConstants.spacingLG),
          if (canCancel)
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error, foregroundColor: Theme.of(context).colorScheme.onError),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Cancel booking?'),
                    content: const Text('This will cancel the demo booking and release the simulated slot.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cancel Booking')),
                    ],
                  ),
                );
                if (confirm != true || !context.mounted) return;
                await context.read<BookingProvider>().cancelBooking(booking.id);
                await context.read<ParkingProvider>().releaseSlot(locationId: booking.locationId, slotId: booking.slotId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking cancelled and slot released (demo).')));
                }
              },
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancel Booking'),
            )
          else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppConstants.spacingMD),
                child: Text('This booking cannot be cancelled (already completed/cancelled or ended).'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 130, child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
        Expanded(child: Text(value)),
      ]),
    );
  }
}
