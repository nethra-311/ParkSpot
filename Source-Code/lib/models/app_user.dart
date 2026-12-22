import 'enums.dart';

/// Represents a local user or demo administrator profile.
///
/// ParkSpot MVP requires no login/authentication; these profiles identify
/// who created a demo booking or performed an admin action locally.
class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phone = '',
    this.defaultVehicleNumber = '',
    this.defaultVehicleType = VehicleType.car,
    this.isDemoProfile = true,
  });

  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final String phone;
  final String defaultVehicleNumber;
  final VehicleType defaultVehicleType;
  final bool isDemoProfile;

  bool get isAdmin => role.canManageLocations;

  AppUser copyWith({
    String? id,
    String? fullName,
    String? email,
    UserRole? role,
    String? phone,
    String? defaultVehicleNumber,
    VehicleType? defaultVehicleType,
    bool? isDemoProfile,
  }) {
    return AppUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      defaultVehicleNumber: defaultVehicleNumber ?? this.defaultVehicleNumber,
      defaultVehicleType: defaultVehicleType ?? this.defaultVehicleType,
      isDemoProfile: isDemoProfile ?? this.isDemoProfile,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'email': email,
      'role': role.name,
      'phone': phone,
      'defaultVehicleNumber': defaultVehicleNumber,
      'defaultVehicleType': defaultVehicleType.name,
      'isDemoProfile': isDemoProfile,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? 'Demo User',
      email: json['email'] as String? ?? '',
      role: UserRole.fromName(json['role'] as String?),
      phone: json['phone'] as String? ?? '',
      defaultVehicleNumber: json['defaultVehicleNumber'] as String? ?? '',
      defaultVehicleType:
          VehicleType.fromName(json['defaultVehicleType'] as String?),
      isDemoProfile: json['isDemoProfile'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppUser &&
        other.id == id &&
        other.fullName == fullName &&
        other.email == email &&
        other.role == role &&
        other.phone == phone &&
        other.defaultVehicleNumber == defaultVehicleNumber &&
        other.defaultVehicleType == defaultVehicleType &&
        other.isDemoProfile == isDemoProfile;
  }

  @override
  int get hashCode => Object.hash(
        id,
        fullName,
        email,
        role,
        phone,
        defaultVehicleNumber,
        defaultVehicleType,
        isDemoProfile,
      );
}
