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

  test('ParkingFilters distance filter and nearestFirst sort work', () {
    final locations = DemoParkingData.buildLocations(timestamp: DateTime(2026, 1, 1));
    const nearbyFilter = ParkingFilters(
      maxDistanceKm: 3,
      sortBy: ParkingSortOption.nearestFirst,
    );
    final nearby = nearbyFilter.apply(locations);
    expect(nearby, isNotEmpty);
    for (final loc in nearby) {
      expect(distanceKmFrom(loc) <= 3.0, true);
    }
    for (var i = 1; i < nearby.length; i++) {
      expect(distanceKmFrom(nearby[i]) >= distanceKmFrom(nearby[i - 1]), true);
    }
  });

  test('ParkingFilters combines price, distance, and vehicle type', () {
    final locations = DemoParkingData.buildLocations(timestamp: DateTime(2026, 1, 1));
    const combined = ParkingFilters(
      maxPricePerHour: 40,
      maxDistanceKm: 10,
      vehicleType: VehicleType.ev,
    );
    final result = combined.apply(locations);
    for (final loc in result) {
      expect(loc.pricePerHour <= 40, true);
      expect(distanceKmFrom(loc) <= 10.0, true);
      expect(loc.vehicleTypes.contains(VehicleType.ev), true);
    }
  });
}
