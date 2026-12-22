import 'enums.dart';
import 'parking_location.dart';

/// Sort orders supported by the Map and Availability parking views.
enum ParkingSortOption {
  defaultOrder,
  priceLowToHigh,
  priceHighToLow,
  mostAvailable,
  nameAZ;

  String get label => switch (this) {
        ParkingSortOption.defaultOrder => 'Default',
        ParkingSortOption.priceLowToHigh => 'Lowest Price',
        ParkingSortOption.priceHighToLow => 'Highest Price',
        ParkingSortOption.mostAvailable => 'Most Available',
        ParkingSortOption.nameAZ => 'Name A–Z',
      };
}

/// Combined search query, filter criteria, and sort option shared between
/// the interactive Map screen and Availability parking list.
class ParkingFilters {
  const ParkingFilters({
    this.searchQuery = '',
    this.statusFilter,
    this.maxPricePerHour,
    this.vehicleType,
    this.area,
    this.amenity,
    this.showInactive = true,
    this.sortBy = ParkingSortOption.defaultOrder,
  });

  static const ParkingFilters empty = ParkingFilters();

  final String searchQuery;
  final AvailabilityStatus? statusFilter;
  final double? maxPricePerHour;
  final VehicleType? vehicleType;
  final String? area;
  final String? amenity;
  final bool showInactive;
  final ParkingSortOption sortBy;

  String get trimmedQuery => searchQuery.trim();

  bool get hasSearchQuery => trimmedQuery.isNotEmpty;

  /// Number of active criteria excluding the text search query.
  int get activeFilterCount {
    var count = 0;
    if (statusFilter != null) count += 1;
    if (maxPricePerHour != null) count += 1;
    if (vehicleType != null) count += 1;
    if (area != null && area!.isNotEmpty) count += 1;
    if (amenity != null && amenity!.isNotEmpty) count += 1;
    if (!showInactive) count += 1;
    if (sortBy != ParkingSortOption.defaultOrder) count += 1;
    return count;
  }

  bool get hasActiveFilters => hasSearchQuery || activeFilterCount > 0;

  ParkingFilters copyWith({
    String? searchQuery,
    AvailabilityStatus? statusFilter,
    bool clearStatusFilter = false,
    double? maxPricePerHour,
    bool clearMaxPrice = false,
    VehicleType? vehicleType,
    bool clearVehicleType = false,
    String? area,
    bool clearArea = false,
    String? amenity,
    bool clearAmenity = false,
    bool? showInactive,
    ParkingSortOption? sortBy,
  }) {
    return ParkingFilters(
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      maxPricePerHour:
          clearMaxPrice ? null : (maxPricePerHour ?? this.maxPricePerHour),
      vehicleType: clearVehicleType ? null : (vehicleType ?? this.vehicleType),
      area: clearArea ? null : (area ?? this.area),
      amenity: clearAmenity ? null : (amenity ?? this.amenity),
      showInactive: showInactive ?? this.showInactive,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  /// Applies search + all filter criteria (logical AND) and sorts the result.
  List<ParkingLocation> apply(List<ParkingLocation> locations) {
    final query = trimmedQuery.toLowerCase();

    final filtered = locations.where((loc) {
      // Inactive visibility (always include if user explicitly filters Inactive)
      if (!showInactive &&
          !loc.isActive &&
          statusFilter != AvailabilityStatus.inactive) {
        return false;
      }

      // Search by name, address, or area
      if (query.isNotEmpty) {
        final haystack =
            '${loc.name} ${loc.address} ${loc.area}'.toLowerCase();
        if (!haystack.contains(query)) return false;
      }

      // Availability status filter
      if (statusFilter != null && loc.availabilityStatus != statusFilter) {
        return false;
      }

      // Maximum hourly parking charge filter
      if (maxPricePerHour != null && loc.pricePerHour > maxPricePerHour!) {
        return false;
      }

      // Vehicle type filter
      if (vehicleType != null && !loc.vehicleTypes.contains(vehicleType)) {
        return false;
      }

      // Area filter
      if (area != null && area!.isNotEmpty && loc.area != area) {
        return false;
      }

      // Amenity filter
      if (amenity != null &&
          amenity!.isNotEmpty &&
          !loc.amenities.contains(amenity)) {
        return false;
      }

      return true;
    }).toList();

    switch (sortBy) {
      case ParkingSortOption.defaultOrder:
        break;
      case ParkingSortOption.priceLowToHigh:
        filtered.sort((a, b) => a.pricePerHour.compareTo(b.pricePerHour));
      case ParkingSortOption.priceHighToLow:
        filtered.sort((a, b) => b.pricePerHour.compareTo(a.pricePerHour));
      case ParkingSortOption.mostAvailable:
        filtered.sort((a, b) => b.availableSlots.compareTo(a.availableSlots));
      case ParkingSortOption.nameAZ:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }

    return List<ParkingLocation>.unmodifiable(filtered);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ParkingFilters &&
        other.searchQuery == searchQuery &&
        other.statusFilter == statusFilter &&
        other.maxPricePerHour == maxPricePerHour &&
        other.vehicleType == vehicleType &&
        other.area == area &&
        other.amenity == amenity &&
        other.showInactive == showInactive &&
        other.sortBy == sortBy;
  }

  @override
  int get hashCode => Object.hash(
        searchQuery,
        statusFilter,
        maxPricePerHour,
        vehicleType,
        area,
        amenity,
        showInactive,
        sortBy,
      );
}
