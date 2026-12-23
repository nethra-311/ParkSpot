import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../repositories/booking_repository.dart';

class BookingProvider extends ChangeNotifier {
  BookingProvider({required BookingRepository repository})
      : _repository = repository;

  final BookingRepository _repository;

  List<Booking> _bookings = <Booking>[];
  bool _isLoading = false;
  String? _error;

  List<Booking> get bookings => List.unmodifiable(_bookings);
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Booking> get upcomingBookings {
    final now = DateTime.now();
    final list = _bookings
        .where((b) => b.effectiveStatus(now) == BookingStatus.confirmed && b.endTime.isAfter(now))
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return list;
  }

  List<Booking> get pastBookings {
    final now = DateTime.now();
    final list = _bookings
        .where((b) {
          final s = b.effectiveStatus(now);
          return s == BookingStatus.completed || s == BookingStatus.cancelled || b.endTime.isBefore(now);
        })
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
    return list;
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _bookings = await _repository.getBookings();
    } catch (e) {
      _error = 'Could not load bookings from local storage.';
      _bookings = <Booking>[];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addBooking(Booking booking) async {
    _bookings = <Booking>[booking, ..._bookings];
    notifyListeners();
    await _repository.saveBookings(_bookings);
  }

  Future<void> cancelBooking(String bookingId) async {
    final now = DateTime.now();
    _bookings = _bookings.map((b) {
      if (b.id != bookingId) return b;
      if (b.status != BookingStatus.confirmed) return b;
      return b.copyWith(status: BookingStatus.cancelled, cancelledAt: now);
    }).toList();
    notifyListeners();
    await _repository.saveBookings(_bookings);
  }

  Booking? byId(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }
}
