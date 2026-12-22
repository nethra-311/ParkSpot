import 'enums.dart';

/// Represents a local parking slot reservation (demo booking, no real payment).
class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.userName,
    required this.locationId,
    required this.locationName,
    required this.slotId,
    required this.slotLabel,
    required this.vehicleNumber,
    required this.vehicleType,
    required this.startTime,
    required this.endTime,
    required this.pricePerHour,
    required this.totalCharge,
    required this.status,
    required this.createdAt,
    this.cancelledAt,
    this.isSimulatedDemo = true,
  });

  final String id;
  final String userId;
  final String userName;
  final String locationId;
  final String locationName;
  final String slotId;
  final String slotLabel;
  final String vehicleNumber;
  final VehicleType vehicleType;
  final DateTime startTime;
  final DateTime endTime;
  final double pricePerHour;
  final double totalCharge;
  final BookingStatus status;
  final DateTime createdAt;
  final DateTime? cancelledAt;
  final bool isSimulatedDemo;

  Duration get duration {
    final diff = endTime.difference(startTime);
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Billable duration in hours (minimum 1 hour rounded up to full hours).
  int get billableHours {
    final minutes = duration.inMinutes;
    if (minutes <= 0) return 0;
    return (minutes / 60).ceil();
  }

  /// Computes effective display status so past confirmed bookings show as completed.
  BookingStatus effectiveStatus([DateTime? now]) {
    final reference = now ?? DateTime.now();
    if (status == BookingStatus.confirmed && endTime.isBefore(reference)) {
      return BookingStatus.completed;
    }
    return status;
  }

  Booking copyWith({
    String? id,
    String? userId,
    String? userName,
    String? locationId,
    String? locationName,
    String? slotId,
    String? slotLabel,
    String? vehicleNumber,
    VehicleType? vehicleType,
    DateTime? startTime,
    DateTime? endTime,
    double? pricePerHour,
    double? totalCharge,
    BookingStatus? status,
    DateTime? createdAt,
    DateTime? cancelledAt,
    bool? isSimulatedDemo,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      locationId: locationId ?? this.locationId,
      locationName: locationName ?? this.locationName,
      slotId: slotId ?? this.slotId,
      slotLabel: slotLabel ?? this.slotLabel,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      totalCharge: totalCharge ?? this.totalCharge,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      isSimulatedDemo: isSimulatedDemo ?? this.isSimulatedDemo,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'userName': userName,
      'locationId': locationId,
      'locationName': locationName,
      'slotId': slotId,
      'slotLabel': slotLabel,
      'vehicleNumber': vehicleNumber,
      'vehicleType': vehicleType.name,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'pricePerHour': pricePerHour,
      'totalCharge': totalCharge,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'cancelledAt': cancelledAt?.toIso8601String(),
      'isSimulatedDemo': isSimulatedDemo,
    };
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    final start = DateTime.tryParse(json['startTime'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final end = DateTime.tryParse(json['endTime'] as String? ?? '') ?? start;

    return Booking(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? 'Demo User',
      locationId: json['locationId'] as String? ?? '',
      locationName: json['locationName'] as String? ?? '',
      slotId: json['slotId'] as String? ?? '',
      slotLabel: json['slotLabel'] as String? ?? '',
      vehicleNumber: json['vehicleNumber'] as String? ?? '',
      vehicleType: VehicleType.fromName(json['vehicleType'] as String?),
      startTime: start,
      endTime: end,
      pricePerHour: (json['pricePerHour'] as num?)?.toDouble() ?? 0,
      totalCharge: (json['totalCharge'] as num?)?.toDouble() ?? 0,
      status: BookingStatus.fromName(json['status'] as String?),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? start,
      cancelledAt: json['cancelledAt'] != null
          ? DateTime.tryParse(json['cancelledAt'].toString())
          : null,
      isSimulatedDemo: json['isSimulatedDemo'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Booking &&
        other.id == id &&
        other.userId == userId &&
        other.userName == userName &&
        other.locationId == locationId &&
        other.locationName == locationName &&
        other.slotId == slotId &&
        other.slotLabel == slotLabel &&
        other.vehicleNumber == vehicleNumber &&
        other.vehicleType == vehicleType &&
        other.startTime == startTime &&
        other.endTime == endTime &&
        other.pricePerHour == pricePerHour &&
        other.totalCharge == totalCharge &&
        other.status == status &&
        other.createdAt == createdAt &&
        other.cancelledAt == cancelledAt &&
        other.isSimulatedDemo == isSimulatedDemo;
  }

  @override
  int get hashCode => Object.hash(
        id,
        userId,
        userName,
        locationId,
        locationName,
        slotId,
        slotLabel,
        vehicleNumber,
        vehicleType,
        startTime,
        endTime,
        pricePerHour,
        totalCharge,
        status,
        createdAt,
        cancelledAt,
        isSimulatedDemo,
      );
}
