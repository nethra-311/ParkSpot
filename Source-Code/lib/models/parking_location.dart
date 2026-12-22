import 'enums.dart';

/// Represents a parking location shown on the map, dashboard, and admin panel.
///
/// NOTE: During the MVP, [availableSlots] and [availabilityStatus] are
/// **simulated demo data**, not live sensor readings.
class ParkingLocation {
  const ParkingLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.totalSlots,
    required this.availableSlots,
    required this.pricePerHour,
    required this.vehicleTypes,
    this.amenities = const <String>[],
    this.isActive = true,
    required this.lastUpdated,
    this.dataSource = DataSourceMode.demo,
    this.availabilityNote = defaultSimulatedNote,
  });

  static const String defaultSimulatedNote =
      'Simulated demo availability — not live parking information.';

  final String id;
  final String name;
  final String address;
  final String area;
  final double latitude;
  final double longitude;
  final int totalSlots;
  final int availableSlots;
  final double pricePerHour;
  final List<VehicleType> vehicleTypes;
  final List<String> amenities;
  final bool isActive;
  final DateTime lastUpdated;
  final DataSourceMode dataSource;
  final String availabilityNote;

  bool get isSimulated => dataSource.isSimulated;

  int get occupiedSlots =>
      (totalSlots - availableSlots).clamp(0, totalSlots < 0 ? 0 : totalSlots);

  double get occupancyRate =>
      totalSlots <= 0 ? 1.0 : (occupiedSlots / totalSlots).clamp(0.0, 1.0);

  AvailabilityStatus get availabilityStatus => AvailabilityStatus.fromCounts(
        availableSlots: availableSlots,
        totalSlots: totalSlots,
        isActive: isActive,
      );

  bool get hasAvailableSlots => isActive && availableSlots > 0;

  ParkingLocation copyWith({
    String? id,
    String? name,
    String? address,
    String? area,
    double? latitude,
    double? longitude,
    int? totalSlots,
    int? availableSlots,
    double? pricePerHour,
    List<VehicleType>? vehicleTypes,
    List<String>? amenities,
    bool? isActive,
    DateTime? lastUpdated,
    DataSourceMode? dataSource,
    String? availabilityNote,
  }) {
    return ParkingLocation(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      area: area ?? this.area,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      totalSlots: totalSlots ?? this.totalSlots,
      availableSlots: availableSlots ?? this.availableSlots,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      vehicleTypes: vehicleTypes ?? this.vehicleTypes,
      amenities: amenities ?? this.amenities,
      isActive: isActive ?? this.isActive,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      dataSource: dataSource ?? this.dataSource,
      availabilityNote: availabilityNote ?? this.availabilityNote,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'address': address,
      'area': area,
      'latitude': latitude,
      'longitude': longitude,
      'totalSlots': totalSlots,
      'availableSlots': availableSlots,
      'pricePerHour': pricePerHour,
      'vehicleTypes': vehicleTypes.map((v) => v.name).toList(growable: false),
      'amenities': amenities,
      'isActive': isActive,
      'lastUpdated': lastUpdated.toIso8601String(),
      'dataSource': dataSource.name,
      'availabilityNote': availabilityNote,
    };
  }

  factory ParkingLocation.fromJson(Map<String, dynamic> json) {
    final rawTypes = json['vehicleTypes'] as List<dynamic>? ?? const [];
    final rawAmenities = json['amenities'] as List<dynamic>? ?? const [];
    final total = (json['totalSlots'] as num?)?.toInt() ?? 0;
    final available = (json['availableSlots'] as num?)?.toInt() ?? 0;

    return ParkingLocation(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unnamed Location',
      address: json['address'] as String? ?? '',
      area: json['area'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      totalSlots: total,
      availableSlots: available.clamp(0, total < 0 ? 0 : total),
      pricePerHour: (json['pricePerHour'] as num?)?.toDouble() ?? 0,
      vehicleTypes: rawTypes
          .map((e) => VehicleType.fromName(e?.toString()))
          .toList(growable: false),
      amenities: rawAmenities.map((e) => e.toString()).toList(growable: false),
      isActive: json['isActive'] as bool? ?? true,
      lastUpdated: DateTime.tryParse(json['lastUpdated'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      dataSource: DataSourceMode.fromName(json['dataSource'] as String?),
      availabilityNote:
          json['availabilityNote'] as String? ?? defaultSimulatedNote,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ParkingLocation &&
        other.id == id &&
        other.name == name &&
        other.address == address &&
        other.area == area &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.totalSlots == totalSlots &&
        other.availableSlots == availableSlots &&
        other.pricePerHour == pricePerHour &&
        _listEquals(other.vehicleTypes, vehicleTypes) &&
        _listEquals(other.amenities, amenities) &&
        other.isActive == isActive &&
        other.lastUpdated == lastUpdated &&
        other.dataSource == dataSource &&
        other.availabilityNote == availabilityNote;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        address,
        area,
        latitude,
        longitude,
        totalSlots,
        availableSlots,
        pricePerHour,
        Object.hashAll(vehicleTypes),
        Object.hashAll(amenities),
        isActive,
        lastUpdated,
        dataSource,
        availabilityNote,
      );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
