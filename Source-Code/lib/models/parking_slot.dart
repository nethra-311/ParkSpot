import 'enums.dart';

/// Represents an individual parking bay within a [ParkingLocation].
///
/// NOTE: [isAvailable] represents **simulated demo availability** in the MVP,
/// not real-time hardware sensor status.
class ParkingSlot {
  const ParkingSlot({
    required this.id,
    required this.locationId,
    required this.label,
    required this.type,
    required this.isAvailable,
    this.floor = 'Ground',
    this.lastUpdated,
    this.dataSource = DataSourceMode.demo,
  });

  final String id;
  final String locationId;
  final String label;
  final VehicleType type;
  final bool isAvailable;
  final String floor;
  final DateTime? lastUpdated;
  final DataSourceMode dataSource;

  bool get isSimulated => dataSource.isSimulated;

  AvailabilityStatus get status =>
      isAvailable ? AvailabilityStatus.available : AvailabilityStatus.full;

  ParkingSlot copyWith({
    String? id,
    String? locationId,
    String? label,
    VehicleType? type,
    bool? isAvailable,
    String? floor,
    DateTime? lastUpdated,
    DataSourceMode? dataSource,
  }) {
    return ParkingSlot(
      id: id ?? this.id,
      locationId: locationId ?? this.locationId,
      label: label ?? this.label,
      type: type ?? this.type,
      isAvailable: isAvailable ?? this.isAvailable,
      floor: floor ?? this.floor,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      dataSource: dataSource ?? this.dataSource,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'locationId': locationId,
      'label': label,
      'type': type.name,
      'isAvailable': isAvailable,
      'floor': floor,
      'lastUpdated': lastUpdated?.toIso8601String(),
      'dataSource': dataSource.name,
    };
  }

  factory ParkingSlot.fromJson(Map<String, dynamic> json) {
    return ParkingSlot(
      id: json['id'] as String? ?? '',
      locationId: json['locationId'] as String? ?? '',
      label: json['label'] as String? ?? '',
      type: VehicleType.fromName(json['type'] as String?),
      isAvailable: json['isAvailable'] as bool? ?? false,
      floor: json['floor'] as String? ?? 'Ground',
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.tryParse(json['lastUpdated'].toString())
          : null,
      dataSource: DataSourceMode.fromName(json['dataSource'] as String?),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ParkingSlot &&
        other.id == id &&
        other.locationId == locationId &&
        other.label == label &&
        other.type == type &&
        other.isAvailable == isAvailable &&
        other.floor == floor &&
        other.lastUpdated == lastUpdated &&
        other.dataSource == dataSource;
  }

  @override
  int get hashCode => Object.hash(
        id,
        locationId,
        label,
        type,
        isAvailable,
        floor,
        lastUpdated,
        dataSource,
      );
}
