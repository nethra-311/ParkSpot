import '../models/models.dart';
import '../services/storage_service.dart';

abstract class BookingRepository {
  Future<List<Booking>> getBookings();
  Future<void> saveBookings(List<Booking> bookings);
}

class LocalBookingRepository implements BookingRepository {
  LocalBookingRepository(this._storage);

  final StorageService _storage;

  @override
  Future<List<Booking>> getBookings() async {
    final raw = _storage.readJsonList(StorageService.bookingsKey);
    if (raw == null) return <Booking>[];
    try {
      return raw.map(Booking.fromJson).toList();
    } catch (_) {
      await _storage.remove(StorageService.bookingsKey);
      return <Booking>[];
    }
  }

  @override
  Future<void> saveBookings(List<Booking> bookings) async {
    await _storage.saveJsonList(
      StorageService.bookingsKey,
      bookings.map((e) => e.toJson()).toList(),
    );
  }
}
