import 'booking.dart';
import 'enums.dart';
import 'parking_location.dart';

/// Derived aggregate metrics displayed on the Availability Dashboard and Admin tab.
///
/// Clearly marks whether counts come from simulated demo data or a live feed.
class ParkingStats {
  const ParkingStats({
    required this.totalLocations,
    required this.activeLocations,
    required this.totalSlots,
    required this.availableSlots,
    required this.occupiedSlots,
    required this.totalBookings,
    required this.activeBookings,
    required this.totalBookingValue,
    this.dataSource = DataSourceMode.demo,
    this.disclaimer = ParkingLocation.defaultSimulatedNote,
  });

  final int totalLocations;
  final int activeLocations;
  final int totalSlots;
  final int availableSlots;
  final int occupiedSlots;
  final int totalBookings;
  final int activeBookings;
  final double totalBookingValue;
  final DataSourceMode dataSource;
  final String disclaimer;

  bool get isSimulated => dataSource.isSimulated;

  double get availabilityRate =>
      totalSlots <= 0 ? 0.0 : (availableSlots / totalSlots).clamp(0.0, 1.0);

  factory ParkingStats.fromData({
    required List<ParkingLocation> locations,
    required List<Booking> bookings,
    DataSourceMode dataSource = DataSourceMode.demo,
    DateTime? now,
  }) {
    final activeLocs = locations.where((l) => l.isActive).toList();
    var totalSlots = 0;
    var availableSlots = 0;

    for (final loc in activeLocs) {
      totalSlots += loc.totalSlots;
      availableSlots += loc.availableSlots;
    }

    final activeBookingCount = bookings
        .where((b) => b.effectiveStatus(now) == BookingStatus.confirmed)
        .length;

    final bookingValue = bookings
        .where((b) => b.status != BookingStatus.cancelled)
        .fold<double>(0, (sum, b) => sum + b.totalCharge);

    return ParkingStats(
      totalLocations: locations.length,
      activeLocations: activeLocs.length,
      totalSlots: totalSlots,
      availableSlots: availableSlots,
      occupiedSlots: (totalSlots - availableSlots).clamp(0, totalSlots),
      totalBookings: bookings.length,
      activeBookings: activeBookingCount,
      totalBookingValue: bookingValue,
      dataSource: dataSource,
      disclaimer: dataSource.isSimulated
          ? ParkingLocation.defaultSimulatedNote
          : 'Live parking sensor metrics.',
    );
  }
}
