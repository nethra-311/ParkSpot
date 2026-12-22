/// Source mode for parking availability and booking records.
///
/// Enables switching from locally simulated demo data to a real-time
/// sensor/API repository later without rewriting UI widgets.
enum DataSourceMode {
  demo,
  live;

  bool get isSimulated => this == DataSourceMode.demo;

  String get label => switch (this) {
        DataSourceMode.demo => 'Simulated Demo Data',
        DataSourceMode.live => 'Live Sensor Feed',
      };

  static DataSourceMode fromName(String? value) {
    for (final mode in DataSourceMode.values) {
      if (mode.name == value) return mode;
    }
    return DataSourceMode.demo;
  }
}

/// Supported vehicle categories for locations, slots, and bookings.
enum VehicleType {
  car,
  bike,
  ev;

  String get label => switch (this) {
        VehicleType.car => 'Car',
        VehicleType.bike => 'Bike',
        VehicleType.ev => 'EV',
      };

  String get description => switch (this) {
        VehicleType.car => 'Four-wheeler / SUV',
        VehicleType.bike => 'Two-wheeler / Scooter',
        VehicleType.ev => 'Electric vehicle with charging',
      };

  static VehicleType fromName(String? value) {
    for (final type in VehicleType.values) {
      if (type.name == value) return type;
    }
    return VehicleType.car;
  }
}

/// Standardized availability status for locations and slots.
///
/// Derived from simulated slot counts during the demo MVP (not live sensors).
enum AvailabilityStatus {
  available,
  limited,
  full,
  inactive;

  String get label => switch (this) {
        AvailabilityStatus.available => 'Available',
        AvailabilityStatus.limited => 'Limited',
        AvailabilityStatus.full => 'Full',
        AvailabilityStatus.inactive => 'Inactive',
      };

  bool get isBookable =>
      this == AvailabilityStatus.available ||
      this == AvailabilityStatus.limited;

  /// Maps free vs. total slots to a semantic status (`<= 25%` free is [limited]).
  static AvailabilityStatus fromCounts({
    required int availableSlots,
    required int totalSlots,
    bool isActive = true,
  }) {
    if (!isActive) return AvailabilityStatus.inactive;
    if (totalSlots <= 0 || availableSlots <= 0) return AvailabilityStatus.full;
    return (availableSlots / totalSlots) <= 0.25
        ? AvailabilityStatus.limited
        : AvailabilityStatus.available;
  }
}

/// Lifecycle state of a parking reservation.
enum BookingStatus {
  confirmed,
  completed,
  cancelled;

  String get label => switch (this) {
        BookingStatus.confirmed => 'Confirmed',
        BookingStatus.completed => 'Completed',
        BookingStatus.cancelled => 'Cancelled',
      };

  bool get isActive => this == BookingStatus.confirmed;

  static BookingStatus fromName(String? value) {
    for (final status in BookingStatus.values) {
      if (status.name == value) return status;
    }
    return BookingStatus.confirmed;
  }
}

/// Role assigned to local demo profiles (no authentication required in MVP).
enum UserRole {
  driver,
  admin;

  String get label => switch (this) {
        UserRole.driver => 'Vehicle Owner',
        UserRole.admin => 'Admin (Demo)',
      };

  bool get canManageLocations => this == UserRole.admin;

  static UserRole fromName(String? value) {
    for (final role in UserRole.values) {
      if (role.name == value) return role;
    }
    return UserRole.driver;
  }
}
