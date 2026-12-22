import '../models/models.dart';

/// Clearly labelled **simulated demonstration seed data** for ParkSpot.
///
/// IMPORTANT:
/// All slot counts, availability states, pricing, user profiles, and bookings
/// below are static demo records—NOT real-time parking sensor feeds.
/// Geographic coordinates approximate public landmarks in Coimbatore, India
/// so map markers render realistically when OpenStreetMap tiles are loaded.
abstract final class DemoParkingData {
  static const DataSourceMode dataSourceMode = DataSourceMode.demo;
  static const String disclaimer =
      'Simulated demo data — parking availability, charges, and bookings are '
      'local demonstration records, not live parking information.';

  static const AppUser demoDriver = AppUser(
    id: 'user-demo-driver',
    fullName: 'Demo Driver',
    email: 'driver@demo.parkspot.local',
    phone: '+91 90000 00001',
    role: UserRole.driver,
    defaultVehicleNumber: 'TN 37 AB 1234',
    defaultVehicleType: VehicleType.car,
    isDemoProfile: true,
  );

  static const AppUser demoAdmin = AppUser(
    id: 'user-demo-admin',
    fullName: 'ParkSpot Demo Admin',
    email: 'admin@demo.parkspot.local',
    phone: '+91 90000 00099',
    role: UserRole.admin,
    defaultVehicleNumber: 'TN 38 PS 0001',
    defaultVehicleType: VehicleType.ev,
    isDemoProfile: true,
  );

  static const List<AppUser> demoUsers = <AppUser>[
    demoDriver,
    demoAdmin,
  ];

  /// Builds 8 realistic demo parking locations covering all status states:
  /// Available (4), Limited (2), Full (1), and Inactive / Maintenance (1).
  static List<ParkingLocation> buildLocations({DateTime? timestamp}) {
    final now = timestamp ?? DateTime.now();
    return <ParkingLocation>[
      ParkingLocation(
        id: 'loc-01',
        name: 'Brookefields Mall Parking',
        address: '67-71 Dr Krishnasamy Mudaliyar Rd, Brooke Bond Layout',
        area: 'RS Puram',
        latitude: 11.0089,
        longitude: 76.9597,
        totalSlots: 24,
        availableSlots: 14,
        pricePerHour: 40,
        vehicleTypes: const [VehicleType.car, VehicleType.bike, VehicleType.ev],
        amenities: const ['Covered', 'EV Charging', 'CCTV', '24/7 Security'],
        isActive: true,
        lastUpdated: now,
        dataSource: DataSourceMode.demo,
        availabilityNote: disclaimer,
      ),
      ParkingLocation(
        id: 'loc-02',
        name: 'Gandhipuram Central Bus Stand Lot',
        address: 'Cross Cut Rd, Gandhipuram',
        area: 'Gandhipuram',
        latitude: 11.0168,
        longitude: 76.9674,
        totalSlots: 20,
        availableSlots: 4,
        pricePerHour: 25,
        vehicleTypes: const [VehicleType.car, VehicleType.bike],
        amenities: const ['CCTV', 'Near Bus Stand'],
        isActive: true,
        lastUpdated: now,
        dataSource: DataSourceMode.demo,
        availabilityNote: disclaimer,
      ),
      ParkingLocation(
        id: 'loc-03',
        name: 'Prozone Mall Multi-Level Deck',
        address: 'SF 201, Sathy Rd, Saravanampatti',
        area: 'Saravanampatti',
        latitude: 11.0558,
        longitude: 76.9939,
        totalSlots: 30,
        availableSlots: 21,
        pricePerHour: 35,
        vehicleTypes: const [VehicleType.car, VehicleType.bike, VehicleType.ev],
        amenities: const ['Covered', 'EV Charging', 'Elevator', 'CCTV'],
        isActive: true,
        lastUpdated: now,
        dataSource: DataSourceMode.demo,
        availabilityNote: disclaimer,
      ),
      ParkingLocation(
        id: 'loc-04',
        name: 'KMCH Hospital Visitor Parking',
        address: '99 Avinashi Rd, Peelamedu',
        area: 'Peelamedu',
        latitude: 11.0352,
        longitude: 77.0419,
        totalSlots: 16,
        availableSlots: 0,
        pricePerHour: 30,
        vehicleTypes: const [VehicleType.car, VehicleType.bike],
        amenities: const ['Wheelchair Access', '24/7 Security', 'CCTV'],
        isActive: true,
        lastUpdated: now,
        dataSource: DataSourceMode.demo,
        availabilityNote: disclaimer,
      ),
      ParkingLocation(
        id: 'loc-05',
        name: 'Race Course Park East Bay',
        address: 'Race Course Rd, Near Thomas Park',
        area: 'Race Course',
        latitude: 10.9985,
        longitude: 76.9765,
        totalSlots: 12,
        availableSlots: 7,
        pricePerHour: 20,
        vehicleTypes: const [VehicleType.car, VehicleType.bike],
        amenities: const ['Open Air', 'Shaded'],
        isActive: true,
        lastUpdated: now,
        dataSource: DataSourceMode.demo,
        availabilityNote: disclaimer,
      ),
      ParkingLocation(
        id: 'loc-06',
        name: 'Coimbatore Junction Station Lot',
        address: 'State Bank Rd, Gopalapuram',
        area: 'Gopalapuram',
        latitude: 10.9974,
        longitude: 76.9665,
        totalSlots: 18,
        availableSlots: 3,
        pricePerHour: 30,
        vehicleTypes: const [VehicleType.car, VehicleType.bike, VehicleType.ev],
        amenities: const ['Near Rail Station', 'CCTV', '24/7 Security'],
        isActive: true,
        lastUpdated: now,
        dataSource: DataSourceMode.demo,
        availabilityNote: disclaimer,
      ),
      ParkingLocation(
        id: 'loc-07',
        name: 'Coimbatore Airport Express Parking',
        address: 'Civil Aerodrome Post, Avinashi Rd',
        area: 'Peelamedu',
        latitude: 11.0300,
        longitude: 77.0434,
        totalSlots: 24,
        availableSlots: 16,
        pricePerHour: 50,
        vehicleTypes: const [VehicleType.car, VehicleType.ev],
        amenities: const ['Covered', 'EV Charging', 'CCTV', 'Valet (Demo)'],
        isActive: true,
        lastUpdated: now,
        dataSource: DataSourceMode.demo,
        availabilityNote: disclaimer,
      ),
      ParkingLocation(
        id: 'loc-08',
        name: 'DB Road Market Annex (Maintenance)',
        address: 'Diwan Bahadur Rd, RS Puram',
        area: 'RS Puram',
        latitude: 11.0072,
        longitude: 76.9498,
        totalSlots: 10,
        availableSlots: 0,
        pricePerHour: 15,
        vehicleTypes: const [VehicleType.car, VehicleType.bike],
        amenities: const ['Open Air'],
        isActive: false,
        lastUpdated: now,
        dataSource: DataSourceMode.demo,
        availabilityNote:
            'Simulated demo location marked inactive for maintenance testing.',
      ),
    ];
  }

  /// Generates slot inventory whose available counts exactly match each
  /// location's [ParkingLocation.availableSlots].
  static List<ParkingSlot> buildSlots({
    List<ParkingLocation>? locations,
    DateTime? timestamp,
  }) {
    final now = timestamp ?? DateTime.now();
    final seededLocations = locations ?? buildLocations(timestamp: now);
    final slots = <ParkingSlot>[];

    const floors = <String>['B1', 'Ground', 'L1', 'L2'];

    for (final loc in seededLocations) {
      final types =
          loc.vehicleTypes.isEmpty ? const [VehicleType.car] : loc.vehicleTypes;
      final occupiedCount = loc.isActive
          ? (loc.totalSlots - loc.availableSlots).clamp(0, loc.totalSlots)
          : loc.totalSlots;

      for (var i = 0; i < loc.totalSlots; i++) {
        final floorIndex = i ~/ 8;
        final floor = floors[floorIndex < floors.length ? floorIndex : 0];
        final bayNumber = (i % 8) + 1;
        final prefix = floor == 'Ground' ? 'G' : floor;
        final label = '$prefix-${bayNumber.toString().padLeft(2, '0')}';

        slots.add(
          ParkingSlot(
            id: '${loc.id}-s${(i + 1).toString().padLeft(2, '0')}',
            locationId: loc.id,
            label: label,
            type: types[i % types.length],
            isAvailable: loc.isActive && i >= occupiedCount,
            floor: floor,
            lastUpdated: now,
            dataSource: DataSourceMode.demo,
          ),
        );
      }
    }

    return slots;
  }

  /// Seeds two sample local bookings consistent with the generated slot IDs:
  /// - One upcoming confirmed booking on `loc-01-s01` (already marked occupied)
  /// - One completed historical booking for Booking History previews
  static List<Booking> buildBookings({DateTime? timestamp}) {
    final now = timestamp ?? DateTime.now();
    final upcomingStart = now.add(const Duration(hours: 2));
    final upcomingEnd = upcomingStart.add(const Duration(hours: 2));
    final pastStart = now.subtract(const Duration(days: 2, hours: 3));
    final pastEnd = pastStart.add(const Duration(hours: 3));

    return <Booking>[
      Booking(
        id: 'BK-DEMO-1001',
        userId: demoDriver.id,
        userName: demoDriver.fullName,
        locationId: 'loc-01',
        locationName: 'Brookefields Mall Parking',
        slotId: 'loc-01-s01',
        slotLabel: 'B1-01',
        vehicleNumber: demoDriver.defaultVehicleNumber,
        vehicleType: VehicleType.car,
        startTime: upcomingStart,
        endTime: upcomingEnd,
        pricePerHour: 40,
        totalCharge: 80,
        status: BookingStatus.confirmed,
        createdAt: now.subtract(const Duration(minutes: 25)),
        isSimulatedDemo: true,
      ),
      Booking(
        id: 'BK-DEMO-1000',
        userId: demoDriver.id,
        userName: demoDriver.fullName,
        locationId: 'loc-03',
        locationName: 'Prozone Mall Multi-Level Deck',
        slotId: 'loc-03-s02',
        slotLabel: 'B1-02',
        vehicleNumber: demoDriver.defaultVehicleNumber,
        vehicleType: VehicleType.car,
        startTime: pastStart,
        endTime: pastEnd,
        pricePerHour: 35,
        totalCharge: 105,
        status: BookingStatus.completed,
        createdAt: pastStart.subtract(const Duration(hours: 1)),
        isSimulatedDemo: true,
      ),
    ];
  }
}
