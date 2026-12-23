import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:parkspot/providers/booking_provider.dart';
import 'package:parkspot/providers/parking_provider.dart';
import 'package:parkspot/repositories/booking_repository.dart';
import 'package:parkspot/repositories/parking_repository.dart';
import 'package:parkspot/models/models.dart';
import 'package:parkspot/data/demo_parking_data.dart';
import 'package:parkspot/screens/shell/app_shell.dart';

class _FakeParkingRepo implements ParkingRepository {
  _FakeParkingRepo(this.locations, this.slots);
  List<ParkingLocation> locations;
  List<ParkingSlot> slots;
  @override
  Future<List<ParkingLocation>> getLocations() async => locations;
  @override
  Future<List<ParkingSlot>> getSlots() async => slots;
  @override
  Future<void> saveLocations(List<ParkingLocation> locations) async { this.locations = locations; }
  @override
  Future<void> saveSlots(List<ParkingSlot> slots) async { this.slots = slots; }
}

class _FakeBookingRepo implements BookingRepository {
  _FakeBookingRepo(this.bookings);
  List<Booking> bookings;
  @override
  Future<List<Booking>> getBookings() async => bookings;
  @override
  Future<void> saveBookings(List<Booking> bookings) async { this.bookings = bookings; }
}

void main() {
  testWidgets('App shell renders 4 tabs', (tester) async {
    final locations = DemoParkingData.buildLocations(timestamp: DateTime(2026,1,1));
    final slots = DemoParkingData.buildSlots(locations: locations);
    final parking = ParkingProvider(repository: _FakeParkingRepo(locations, slots));
    await parking.load();
    final booking = BookingProvider(repository: _FakeBookingRepo([]));
    await booking.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ParkingProvider>.value(value: parking),
          ChangeNotifierProvider<BookingProvider>.value(value: booking),
        ],
        child: MaterialApp(
          home: AppShell(
            themeMode: ThemeMode.light,
            onToggleTheme: () {},
            showMapTiles: false, // avoid real OSM tile HTTP requests in widget tests
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Map'), findsWidgets);
    expect(find.text('Availability'), findsWidgets);
    expect(find.text('Bookings'), findsWidgets);
    expect(find.text('Admin'), findsWidgets);
  });
}

