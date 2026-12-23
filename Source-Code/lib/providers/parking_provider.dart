import 'package:flutter/foundation.dart';

import '../data/demo_parking_data.dart';
import '../models/models.dart';
import '../repositories/parking_repository.dart';

/// Shared parking state for Map, Availability, Booking, and Admin.
///
/// Data is seeded from local demo data and optionally persisted locally
/// (SharedPreferences) via [ParkingRepository]. Availability is **simulated
/// demo data** only.
class ParkingProvider extends ChangeNotifier {
  ParkingProvider({
    ParkingRepository? repository,
    List<ParkingLocation>? initialLocations,
    List<ParkingSlot>? initialSlots,
    ParkingFilters initialFilters = ParkingFilters.empty,
  })  : _repository = repository,
        _filters = initialFilters {
    _locations = List<ParkingLocation>.unmodifiable(
      initialLocations ?? DemoParkingData.buildLocations(),
    );
    _slots = List<ParkingSlot>.unmodifiable(
      initialSlots ?? DemoParkingData.buildSlots(locations: _locations),
    );
    _recomputeFiltered();
  }

  final ParkingRepository? _repository;

  List<ParkingLocation> _locations = <ParkingLocation>[];
  List<ParkingSlot> _slots = <ParkingSlot>[];
  List<ParkingLocation> _filteredLocations = <ParkingLocation>[];
  ParkingFilters _filters;
  bool _isLoading = false;
  String? _error;

  List<ParkingLocation> get locations => List.unmodifiable(_locations);
  List<ParkingSlot> get slots => List.unmodifiable(_slots);
  List<ParkingLocation> get filteredLocations => List.unmodifiable(_filteredLocations);
  ParkingFilters get filters => _filters;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<String> get availableAreas {
    final set = <String>{for (final loc in _locations) if (loc.area.isNotEmpty) loc.area};
    final list = set.toList()..sort();
    return List<String>.unmodifiable(list);
  }

  List<String> get availableAmenities {
    final set = <String>{for (final loc in _locations) ...loc.amenities};
    final list = set.toList()..sort();
    return List<String>.unmodifiable(list);
  }

  ParkingStats get allStats => ParkingStats.fromData(
        locations: _locations,
        bookings: const <Booking>[],
        dataSource: DemoParkingData.dataSourceMode,
      );

  ParkingLocation? locationById(String id) {
    for (final l in _locations) {
      if (l.id == id) return l;
    }
    return null;
  }

  List<ParkingSlot> slotsFor(String locationId) {
    final list = _slots.where((s) => s.locationId == locationId).toList()
      ..sort((a, b) => a.label.compareTo(b.label));
    return List<ParkingSlot>.unmodifiable(list);
  }

  Future<void> load() async {
    final repo = _repository;
    if (repo == null) {
      _recomputeFiltered();
      return;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _locations = await repo.getLocations();
      _slots = await repo.getSlots();
      _recomputeFiltered();
    } catch (e) {
      _error = 'Could not load local parking data. Demo data will be used.';
      _locations = DemoParkingData.buildLocations();
      _slots = DemoParkingData.buildSlots(locations: _locations);
      _recomputeFiltered();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    final repo = _repository;
    if (repo == null) return;
    await repo.saveLocations(_locations);
    await repo.saveSlots(_slots);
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

  void setSearchQuery(String query) => updateFilters(_filters.copyWith(searchQuery: query));
  void setStatusFilter(AvailabilityStatus? status) => updateFilters(
        status == null ? _filters.copyWith(clearStatusFilter: true) : _filters.copyWith(statusFilter: status),
      );
  void setMaxPrice(double? maxPrice) => updateFilters(
        maxPrice == null ? _filters.copyWith(clearMaxPrice: true) : _filters.copyWith(maxPricePerHour: maxPrice),
      );
  void setMaxDistanceKm(double? maxKm) => updateFilters(
        maxKm == null ? _filters.copyWith(clearMaxDistance: true) : _filters.copyWith(maxDistanceKm: maxKm),
      );
  double distanceKmTo(ParkingLocation location) => distanceKmFrom(location);
  void setVehicleType(VehicleType? type) => updateFilters(
        type == null ? _filters.copyWith(clearVehicleType: true) : _filters.copyWith(vehicleType: type),
      );
  void setArea(String? area) => updateFilters(
        (area == null || area.isEmpty) ? _filters.copyWith(clearArea: true) : _filters.copyWith(area: area),
      );
  void setAmenity(String? amenity) => updateFilters(
        (amenity == null || amenity.isEmpty) ? _filters.copyWith(clearAmenity: true) : _filters.copyWith(amenity: amenity),
      );
  void setShowInactive(bool value) => updateFilters(_filters.copyWith(showInactive: value));
  void setSortBy(ParkingSortOption option) => updateFilters(_filters.copyWith(sortBy: option));
  void resetFilters() => updateFilters(ParkingFilters.empty);

  Future<void> upsertLocation(ParkingLocation location, {List<ParkingSlot>? replacementSlots}) async {
    final index = _locations.indexWhere((l) => l.id == location.id);
    if (index >= 0) {
      _locations = List<ParkingLocation>.from(_locations)..[index] = location;
      if (replacementSlots != null) {
        _slots = [
          ..._slots.where((s) => s.locationId != location.id),
          ...replacementSlots,
        ];
      }
    } else {
      _locations = <ParkingLocation>[location, ..._locations];
      if (replacementSlots != null) {
        _slots = <ParkingSlot>[..._slots, ...replacementSlots];
      }
    }
    _syncLocationAvailability(location.id);
    _recomputeFiltered();
    notifyListeners();
    await _persist();
  }

  Future<void> deleteLocation(String locationId) async {
    _locations = _locations.where((l) => l.id != locationId).toList();
    _slots = _slots.where((s) => s.locationId != locationId).toList();
    _recomputeFiltered();
    notifyListeners();
    await _persist();
  }

  Future<void> toggleLocationActive(String locationId, bool isActive) async {
    final loc = locationById(locationId);
    if (loc == null) return;
    await upsertLocation(loc.copyWith(isActive: isActive, lastUpdated: DateTime.now()));
  }

  Future<ParkingSlot?> reserveSlot({required String locationId, required String slotId}) async {
    final loc = locationById(locationId);
    if (loc == null || !loc.isActive) return null;
    final slotIndex = _slots.indexWhere((s) => s.id == slotId && s.locationId == locationId);
    if (slotIndex < 0) return null;
    final slot = _slots[slotIndex];
    if (!slot.isAvailable) return null;
    final updatedSlot = slot.copyWith(isAvailable: false, lastUpdated: DateTime.now());
    _slots = List<ParkingSlot>.from(_slots)..[slotIndex] = updatedSlot;
    _syncLocationAvailability(locationId);
    _recomputeFiltered();
    notifyListeners();
    await _persist();
    return updatedSlot;
  }

  Future<void> releaseSlot({required String locationId, required String slotId}) async {
    final slotIndex = _slots.indexWhere((s) => s.id == slotId && s.locationId == locationId);
    if (slotIndex < 0) return;
    final slot = _slots[slotIndex];
    if (slot.isAvailable) return;
    _slots = List<ParkingSlot>.from(_slots)
      ..[slotIndex] = slot.copyWith(isAvailable: true, lastUpdated: DateTime.now());
    _syncLocationAvailability(locationId);
    _recomputeFiltered();
    notifyListeners();
    await _persist();
  }

  void _syncLocationAvailability(String locationId) {
    final index = _locations.indexWhere((l) => l.id == locationId);
    if (index < 0) return;
    final loc = _locations[index];
    final locSlots = _slots.where((s) => s.locationId == locationId).toList();
    final total = locSlots.isNotEmpty ? locSlots.length : loc.totalSlots;
    final available = locSlots.isNotEmpty
        ? locSlots.where((s) => s.isAvailable).length
        : loc.availableSlots.clamp(0, total);
    _locations = List<ParkingLocation>.from(_locations)
      ..[index] = loc.copyWith(
        totalSlots: total,
        availableSlots: available.clamp(0, total),
        lastUpdated: DateTime.now(),
      );
  }
}
