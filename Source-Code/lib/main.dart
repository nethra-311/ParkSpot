import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/booking_provider.dart';
import 'providers/parking_provider.dart';
import 'repositories/booking_repository.dart';
import 'repositories/parking_repository.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await StorageService.create();
  final parkingRepository = LocalParkingRepository(storage);
  final bookingRepository = LocalBookingRepository(storage);

  final parkingProvider = ParkingProvider(repository: parkingRepository);
  final bookingProvider = BookingProvider(repository: bookingRepository);
  await Future.wait([parkingProvider.load(), bookingProvider.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ParkingProvider>.value(value: parkingProvider),
        ChangeNotifierProvider<BookingProvider>.value(value: bookingProvider),
      ],
      child: const ParkSpotApp(),
    ),
  );
}
