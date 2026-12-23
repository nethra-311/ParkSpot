import '../data/demo_parking_data.dart';
import '../models/models.dart';
import '../services/storage_service.dart';

abstract class ParkingRepository {
  Future<List<ParkingLocation>> getLocations();
  Future<List<ParkingSlot>> getSlots();
  Future<void> saveLocations(List<ParkingLocation> locations);
  Future<void> saveSlots(List<ParkingSlot> slots);
}

class LocalParkingRepository implements ParkingRepository {
  LocalParkingRepository(this._storage);

  final StorageService _storage;

  @override
  Future<List<ParkingLocation>> getLocations() async {
    final raw = _storage.readJsonList(StorageService.locationsKey);
    if (raw == null) {
      final seeded = DemoParkingData.buildLocations();
      await saveLocations(seeded);
      return seeded;
    }
    try {
      return raw.map(ParkingLocation.fromJson).toList();
    } catch (_) {
      final seeded = DemoParkingData.buildLocations();
      await saveLocations(seeded);
      return seeded;
    }
  }

  @override
  Future<List<ParkingSlot>> getSlots() async {
    final raw = _storage.readJsonList(StorageService.slotsKey);
    if (raw == null) {
      final locations = await getLocations();
      final seeded = DemoParkingData.buildSlots(locations: locations);
      await saveSlots(seeded);
      return seeded;
    }
    try {
      return raw.map(ParkingSlot.fromJson).toList();
    } catch (_) {
      final locations = await getLocations();
      final seeded = DemoParkingData.buildSlots(locations: locations);
      await saveSlots(seeded);
      return seeded;
    }
  }

  @override
  Future<void> saveLocations(List<ParkingLocation> locations) async {
    await _storage.saveJsonList(
      StorageService.locationsKey,
      locations.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<void> saveSlots(List<ParkingSlot> slots) async {
    await _storage.saveJsonList(
      StorageService.slotsKey,
      slots.map((e) => e.toJson()).toList(),
    );
  }
}
