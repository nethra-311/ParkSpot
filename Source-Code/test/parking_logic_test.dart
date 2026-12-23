import 'package:flutter_test/flutter_test.dart';
import 'package:parkspot/data/demo_parking_data.dart';
import 'package:parkspot/models/models.dart';

void main() {
  test('ParkingFilters search + status filter combine', () {
    final locations = DemoParkingData.buildLocations(timestamp: DateTime(2026, 1, 1));
    const filters = ParkingFilters(searchQuery: 'mall', statusFilter: AvailabilityStatus.available);
    final result = filters.apply(locations);
    expect(result.every((l) => l.name.toLowerCase().contains('mall') || l.address.toLowerCase().contains('mall') || l.area.toLowerCase().contains('mall')), true);
    expect(result.every((l) => l.availabilityStatus == AvailabilityStatus.available), true);
  });

  test('ParkingStats computed from demo locations', () {
    final locations = DemoParkingData.buildLocations(timestamp: DateTime(2026, 1, 1));
    final stats = ParkingStats.fromData(locations: locations, bookings: const []);
    final activeLocations = locations.where((l) => l.isActive);

    expect(stats.totalLocations, locations.length);
    expect(stats.activeLocations, activeLocations.length);
    // Slot totals are calculated from active demo locations only; inactive
    // maintenance locations are excluded from availability totals.
    expect(stats.totalSlots, activeLocations.fold<int>(0, (s, l) => s + l.totalSlots));
    expect(stats.availableSlots, activeLocations.fold<int>(0, (s, l) => s + l.availableSlots));
    expect(stats.occupiedSlots, stats.totalSlots - stats.availableSlots);
  });
}
