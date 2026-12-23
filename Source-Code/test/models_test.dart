import 'package:flutter_test/flutter_test.dart';
import 'package:parkspot/models/models.dart';

void main() {
  test('ParkingLocation json round trip', () {
    final loc = ParkingLocation(
      id: 'l1',
      name: 'Test Lot',
      address: 'Addr',
      area: 'Area',
      latitude: 11.0,
      longitude: 77.0,
      totalSlots: 10,
      availableSlots: 4,
      pricePerHour: 30,
      vehicleTypes: const [VehicleType.car, VehicleType.bike],
      amenities: const ['CCTV'],
      isActive: true,
      lastUpdated: DateTime(2026, 1, 1),
    );
    final json = loc.toJson();
    final back = ParkingLocation.fromJson(json);
    expect(back.id, loc.id);
    expect(back.name, loc.name);
    expect(back.availableSlots, 4);
    expect(back.totalSlots, 10);
    expect(back.vehicleTypes, contains(VehicleType.car));
    expect(back.isSimulated, true);
  });

  test('Booking json round trip', () {
    final b = Booking(
      id: 'b1',
      userId: 'u1',
      userName: 'Demo',
      locationId: 'l1',
      locationName: 'Loc',
      slotId: 's1',
      slotLabel: 'S-01',
      vehicleNumber: 'TN01AB1234',
      vehicleType: VehicleType.car,
      startTime: DateTime(2026, 1, 1, 10),
      endTime: DateTime(2026, 1, 1, 12),
      pricePerHour: 30,
      totalCharge: 60,
      status: BookingStatus.confirmed,
      createdAt: DateTime(2026, 1, 1, 9),
    );
    final back = Booking.fromJson(b.toJson());
    expect(back.id, 'b1');
    expect(back.status, BookingStatus.confirmed);
    expect(back.totalCharge, 60);
    expect(back.isSimulatedDemo, true);
  });
}
