import 'package:flutter/foundation.dart';

import '../data/demo_parking_data.dart';
import '../models/models.dart';

/// Shared parking state powering both the interactive Map and Availability list
/// so search queries and filters always stay synchronized across tabs.
///
/// Uses Flutter's built-in [ChangeNotifier] with zero extra package dependencies
/// and can be wrapped with `ChangeNotifierProvider` directly once `provider` is
/// added in Milestone M2.
///
/// NOTE: Data seeded from [DemoParkingData] is **simulated demo data**, not live
/// parking sensor readings.
class ParkingProvider extends ChangeNotifier {
  ParkingProvider({
    List<ParkingLocation>? initialLocations,
    List<ParkingSlot>? initialSlots,
    ParkingFilters initialFilters = ParkingFilters.empty,
  }) : _filters = initialFilters {
    _locations = List<ParkingLocation>.unmodifiable(
      initialLocations ?? DemoParkingData.buildLocations(),
    );
    _slots = List<ParkingSlot>.unmodifiable(
      initialSlots ?? DemoParkingData.buildSlots(locations: _locations),
    );
    _recomputeFiltered();
  }

  late List<ParkingLocation> _locations;
  late List<ParkingSlot> _slots;
  late List<ParkingLocation> _filteredLocations;
  ParkingFilters _filters;

  List<ParkingLocation> get locations => _locations;
  List<ParkingLocation> get filteredLocations => _filteredLocations;
  ParkingFilters get filters => _filters;

  /// Distinct areas sorted alphabetically for filter chips.
  List<String> get availableAreas {
    final set = <String>{for (final loc in _locations) if (loc.area.isNotEmpty) loc.area};
    final list = set.toList()..sort();
    return List<String>.unmodifiable(list);
  }

  /// Distinct amenities sorted alphabetically for filter chips.
  List<String> get availableAmenities {
    final set = <String>{
      for (final loc in _locations) ...loc.amenities,
    };
    final list = set.toList()..sort();
    return List<String>.unmodifiable(list);
  }

  /// Aggregate stats computed from all seeded demo locations.
  ParkingStats get allStats => ParkingStats.fromData(
        locations: _locations,
        bookings: const <Booking>[],
        dataSource: DemoParkingData.dataSourceMode,
      );

  /// Slot inventory for a specific [locationId].
  List<ParkingSlot> slotsFor(String locationId) {
    return _slots
        .where((s) => s.locationId == locationId)
        .toList(growable: false);
  }

  void _recomputeFiltered() {
    _filteredLocations = _filters.apply(_locations);
  }

  void updateFilters(ParkingFilters next) {
    if (_filters == next) return;
    _filters = next;
    _recomputeFiltered();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    updateFilters(_filters.copyWith(searchQuery: query));
  }

  void setStatusFilter(AvailabilityStatus? status) {
    updateFilters(
      status == null
          ? _filters.copyWith(clearStatusFilter: true)
          : _filters.copyWith(statusFilter: status),
    );
  }

  void setMaxPrice(double? maxPrice) {
    updateFilters(
      maxPrice == null
          ? _filters.copyWith(clearMaxPrice: true)
          : _filters.copyWith(maxPricePerHour: maxPrice),
    );
  }

  void setVehicleType(VehicleType? type) {
    updateFilters(
      type == null
          ? _filters.copyWith(clearVehicleType: true)
          : _filters.copyWith(vehicleType: type),
    );
  }

  void setArea(String? area) {
    updateFilters(
      area == null || area.isEmpty
          ? _filters.copyWith(clearArea: true)
          : _filters.copyWith(area: area),
    );
  }

  void setAmenity(String? amenity) {
    updateFilters(
      amenity == null || amenity.isEmpty
          ? _filters.copyWith(clearAmenity: true)
          : _filters.copyWith(amenity: amenity),
    );
  }

  void setShowInactive(bool value) {
    updateFilters(_filters.copyWith(showInactive: value));
  }

  void setSortBy(ParkingSortOption option) {
    updateFilters(_filters.copyWith(sortBy: option));
  }

  void resetFilters() {
    updateFilters(ParkingFilters.empty);
  }
}
