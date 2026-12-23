import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_constants.dart';
import '../../data/demo_parking_data.dart';
import '../../models/models.dart';
import '../../providers/booking_provider.dart';
import '../../providers/parking_provider.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/section_header.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parking = context.watch<ParkingProvider>();
    final bookings = context.watch<BookingProvider>();
    final locations = parking.locations;
    final stats = ParkingStats.fromData(
      locations: locations,
      bookings: bookings.bookings,
    );
    final totalLocations = stats.totalLocations;
    final totalSlots = stats.totalSlots;
    final availableSlots = stats.availableSlots;
    final occupiedSlots = stats.occupiedSlots;
    final fullLocations = locations.where((l) => l.isActive && l.availableSlots <= 0).length;

    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      children: [
        const DemoDataBanner(
          message: 'Demo Admin view. Changes update local demo data only (no real parking operator/sensor connection).',
        ),
        const SizedBox(height: AppConstants.spacingMD),
        const SectionHeader(
          title: 'Admin Dashboard',
          subtitle: 'Manage demo parking locations and review local demo bookings',
        ),
        const SizedBox(height: AppConstants.spacingMD),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _StatCard(label: 'Locations', value: '$totalLocations', icon: Icons.place_outlined),
            _StatCard(label: 'Total Slots', value: '$totalSlots', icon: Icons.grid_view_rounded),
            _StatCard(label: 'Available', value: '$availableSlots', icon: Icons.event_available_outlined),
            _StatCard(label: 'Occupied', value: '$occupiedSlots', icon: Icons.local_parking_outlined),
            _StatCard(label: 'Full Locations', value: '$fullLocations', icon: Icons.block_outlined),
            _StatCard(label: 'Bookings', value: '${bookings.bookings.length}', icon: Icons.confirmation_number_outlined),
          ],
        ),
        const SizedBox(height: AppConstants.spacingLG),
        SectionHeader(
          title: 'Parking Locations',
          subtitle: 'Add, edit, or remove demo locations',
          actionLabel: 'Add Location',
          onAction: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AdminLocationFormScreen())),
        ),
        const SizedBox(height: AppConstants.spacingSM),
        for (final loc in locations) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Icon(loc.isActive ? Icons.local_parking : Icons.pause_circle_outline)),
              title: Text(loc.name),
              subtitle: Text('${loc.area} • ${loc.availableSlots}/${loc.totalSlots} free • ${AppConstants.currencySymbol}${loc.pricePerHour.toStringAsFixed(0)}/hr\n${loc.isActive ? "Active (simulated)" : "Inactive / maintenance"}'),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'edit') {
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AdminLocationFormScreen(location: loc)));
                  } else if (v == 'toggle') {
                    final actionLabel = loc.isActive ? 'Deactivate' : 'Activate';
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text('$actionLabel location?'),
                        content: Text(
                          loc.isActive
                              ? 'Mark "${loc.name}" as inactive for maintenance in demo data?'
                              : 'Re-activate "${loc.name}" so it appears bookable again?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text(actionLabel),
                          ),
                        ],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      await context
                          .read<ParkingProvider>()
                          .toggleLocationActive(loc.id, !loc.isActive);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              loc.isActive
                                  ? 'Location marked inactive (demo).'
                                  : 'Location marked active (demo).',
                            ),
                          ),
                        );
                      }
                    }
                  } else if (v == 'delete') {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Remove location?'),
                        content: Text('Remove "${loc.name}" from local demo data?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
                        ],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      await context.read<ParkingProvider>().deleteLocation(loc.id);
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo location removed.')));
                    }
                  }
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'toggle', child: Text(loc.isActive ? 'Set inactive' : 'Set active')),
                  const PopupMenuItem(value: 'delete', child: Text('Remove')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 18),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ),
    );
  }
}

class AdminLocationFormScreen extends StatefulWidget {
  const AdminLocationFormScreen({super.key, this.location});
  final ParkingLocation? location;

  @override
  State<AdminLocationFormScreen> createState() => _AdminLocationFormScreenState();
}

class _AdminLocationFormScreenState extends State<AdminLocationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _area;
  late final TextEditingController _lat;
  late final TextEditingController _lng;
  late final TextEditingController _total;
  late final TextEditingController _available;
  late final TextEditingController _price;
  bool _isActive = true;
  final Set<VehicleType> _types = {VehicleType.car};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final l = widget.location;
    _name = TextEditingController(text: l?.name ?? '');
    _address = TextEditingController(text: l?.address ?? '');
    _area = TextEditingController(text: l?.area ?? '');
    _lat = TextEditingController(text: l?.latitude.toString() ?? '');
    _lng = TextEditingController(text: l?.longitude.toString() ?? '');
    _total = TextEditingController(text: l?.totalSlots.toString() ?? '');
    _available = TextEditingController(text: l?.availableSlots.toString() ?? '');
    _price = TextEditingController(text: l?.pricePerHour.toStringAsFixed(0) ?? '');
    _isActive = l?.isActive ?? true;
    _types
      ..clear()
      ..addAll(l?.vehicleTypes ?? const [VehicleType.car]);
  }

  @override
  void dispose() {
    for (final c in [_name, _address, _area, _lat, _lng, _total, _available, _price]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_types.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select at least one vehicle type.')));
      return;
    }
    setState(() => _saving = true);
    final parking = context.read<ParkingProvider>();
    final id = widget.location?.id ?? 'loc-${DateTime.now().millisecondsSinceEpoch}';
    final total = int.parse(_total.text.trim());
    final rawAvailable = int.parse(_available.text.trim()).clamp(0, total);
    final available = _isActive ? rawAvailable : 0;
    final location = ParkingLocation(
      id: id,
      name: _name.text.trim(),
      address: _address.text.trim(),
      area: _area.text.trim(),
      latitude: double.parse(_lat.text.trim()),
      longitude: double.parse(_lng.text.trim()),
      totalSlots: total,
      availableSlots: available.clamp(0, total),
      pricePerHour: double.parse(_price.text.trim()),
      vehicleTypes: _types.toList()..sort((a,b)=>a.name.compareTo(b.name)),
      amenities: widget.location?.amenities ?? const ['CCTV'],
      isActive: _isActive,
      lastUpdated: DateTime.now(),
      dataSource: DataSourceMode.demo,
      availabilityNote: DemoParkingData.disclaimer,
    );

    // Build simple slot inventory when creating new or when total changes.
    List<ParkingSlot>? replacementSlots;
    final old = widget.location;
    if (old == null || old.totalSlots != total) {
      final existing = old == null ? <ParkingSlot>[] : parking.slotsFor(old.id);
      replacementSlots = List<ParkingSlot>.generate(total, (i) {
        final label = 'S-${(i + 1).toString().padLeft(2, '0')}';
        final existingSlot = i < existing.length ? existing[i] : null;
        final isAvail = i < available;
        return ParkingSlot(
          id: existingSlot?.id ?? '$id-slot-${i + 1}',
          locationId: id,
          label: existingSlot?.label ?? label,
          type: existingSlot?.type ?? (_types.contains(VehicleType.car) ? VehicleType.car : _types.first),
          isAvailable: isAvail,
          floor: existingSlot?.floor ?? 'Ground',
          lastUpdated: DateTime.now(),
          dataSource: DataSourceMode.demo,
        );
      });
    } else {
      // adjust availability count across existing slots
      final existing = parking.slotsFor(old.id);
      replacementSlots = <ParkingSlot>[];
      for (var i = 0; i < existing.length; i++) {
        replacementSlots.add(existing[i].copyWith(isAvailable: i < available, lastUpdated: DateTime.now()));
      }
    }

    await parking.upsertLocation(location, replacementSlots: replacementSlots);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.location == null ? 'Demo location added.' : 'Demo location updated.')));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.location != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Location' : 'Add Location')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.spacingMD),
              children: [
                const DemoDataBanner(compact: true, message: 'Admin changes affect local demo data only.'),
                const SizedBox(height: AppConstants.spacingMD),
                TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Parking name'), validator: (v) => v==null||v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 12),
                TextFormField(controller: _address, decoration: const InputDecoration(labelText: 'Address'), validator: (v) => v==null||v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 12),
                TextFormField(controller: _area, decoration: const InputDecoration(labelText: 'Area / City area'), validator: (v) => v==null||v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextFormField(controller: _lat, decoration: const InputDecoration(labelText: 'Latitude'), keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), validator: _latValidator)),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(controller: _lng, decoration: const InputDecoration(labelText: 'Longitude'), keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), validator: _lngValidator)),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextFormField(controller: _total, decoration: const InputDecoration(labelText: 'Total slots'), keyboardType: TextInputType.number, validator: _intValidator)),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(controller: _available, decoration: const InputDecoration(labelText: 'Available slots (simulated)'), keyboardType: TextInputType.number, validator: (v) {
                    final err = _intValidator(v); if (err != null) return err;
                    final total = int.tryParse(_total.text.trim()) ?? 0;
                    final avail = int.tryParse(v!.trim()) ?? 0;
                    if (avail > total) return 'Cannot exceed total';
                    return null;
                  })),
                ]),
                const SizedBox(height: 12),
                TextFormField(controller: _price, decoration: const InputDecoration(labelText: 'Charge per hour (₹)'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  if (n == null || n < 0) return 'Enter a valid price';
                  return null;
                }),
                const SizedBox(height: 12),
                SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Location active'), subtitle: const Text('Inactive locations are shown as unavailable/maintenance (demo).'), value: _isActive, onChanged: (v) => setState(() => _isActive = v)),
                const SizedBox(height: 8),
                Text('Vehicle types', style: Theme.of(context).textTheme.titleSmall),
                Wrap(spacing: 8, children: [
                  for (final t in VehicleType.values)
                    FilterChip(label: Text(t.label), selected: _types.contains(t), onSelected: (s) => setState(() { if (s) _types.add(t); else _types.remove(t); })),
                ]),
                const SizedBox(height: 20),
                FilledButton.icon(onPressed: _saving ? null : _save, icon: const Icon(Icons.save_outlined), label: Text(_saving ? 'Saving...' : (isEdit ? 'Save Changes' : 'Add Location'))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _intValidator(String? v) {
    final n = int.tryParse((v ?? '').trim());
    if (n == null || n < 0) return 'Enter a valid number';
    return null;
  }
  String? _latValidator(String? v) {
    final n = double.tryParse((v ?? '').trim());
    if (n == null || n < -90 || n > 90) return 'Latitude must be -90 to 90';
    return null;
  }
  String? _lngValidator(String? v) {
    final n = double.tryParse((v ?? '').trim());
    if (n == null || n < -180 || n > 180) return 'Longitude must be -180 to 180';
    return null;
  }
}
