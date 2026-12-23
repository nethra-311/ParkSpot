import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_constants.dart';
import '../../models/models.dart';
import '../../data/demo_parking_data.dart';
import '../../providers/booking_provider.dart';
import '../../providers/parking_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/section_header.dart';
import 'booking_confirmation_screen.dart';

class BookSlotScreen extends StatefulWidget {
  const BookSlotScreen({
    super.key,
    required this.location,
    this.initialSlot,
  });

  final ParkingLocation location;
  final ParkingSlot? initialSlot;

  @override
  State<BookSlotScreen> createState() => _BookSlotScreenState();
}

class _BookSlotScreenState extends State<BookSlotScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Demo Driver');
  final _vehicleController = TextEditingController(text: 'TN 37 AB 1234');
  VehicleType _vehicleType = VehicleType.car;
  String? _slotId;
  DateTime _start = DateTime.now().add(const Duration(minutes: 15));
  int _durationHours = 1;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _slotId = widget.initialSlot?.id;
    final firstType = widget.location.vehicleTypes.isNotEmpty ? widget.location.vehicleTypes.first : VehicleType.car;
    _vehicleType = widget.initialSlot?.type ?? firstType;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _vehicleController.dispose();
    super.dispose();
  }

  DateTime get _end => _start.add(Duration(hours: _durationHours));
  double get _total => widget.location.pricePerHour * _durationHours;

  String _fmtDateTime(DateTime dt) {
    final d = '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';
    final t = '${(dt.hour % 12 == 0 ? 12 : dt.hour % 12).toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'PM' : 'AM'}';
    return '$d $t';
  }

  Future<void> _pickStart() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime.now().subtract(const Duration(days: 0)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_start));
    if (time == null || !mounted) return;
    setState(() {
      _start = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      if (_start.isBefore(DateTime.now())) {
        _start = DateTime.now().add(const Duration(minutes: 10));
      }
    });
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_slotId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an available slot.')));
      return;
    }
    setState(() => _saving = true);
    final parking = context.read<ParkingProvider>();
    final bookings = context.read<BookingProvider>();
    final location = parking.locationById(widget.location.id) ?? widget.location;
    final normalizedVehicle = _vehicleController.text.trim().toUpperCase();

    // Prevent duplicate overlapping active bookings for the same vehicle at this location.
    final hasDuplicate = bookings.bookings.any((b) {
      if (b.status != BookingStatus.confirmed) return false;
      if (b.locationId != location.id) return false;
      if (b.vehicleNumber.trim().toUpperCase() != normalizedVehicle) return false;
      return b.startTime.isBefore(_end) && b.endTime.isAfter(_start);
    });
    if (hasDuplicate) {
      setState(() => _saving = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'An overlapping active booking already exists for this vehicle at this location.',
          ),
        ),
      );
      return;
    }

    final slot = parking.slotsFor(location.id).where((s) => s.id == _slotId).cast<ParkingSlot?>().firstWhere((s) => s != null, orElse: () => null);
    if (slot == null || !slot.isAvailable || !location.isActive) {
      setState(() => _saving = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selected slot is no longer available (simulated demo state). Please choose another slot.')));
      return;
    }
    final reserved = await parking.reserveSlot(locationId: location.id, slotId: slot.id);
    if (reserved == null) {
      setState(() => _saving = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not reserve slot. It may have become unavailable.')));
      return;
    }
    final now = DateTime.now();
    final booking = Booking(
      id: 'bk-${now.millisecondsSinceEpoch}',
      userId: DemoParkingData.demoDriver.id,
      userName: _nameController.text.trim(),
      locationId: location.id,
      locationName: location.name,
      slotId: reserved.id,
      slotLabel: reserved.label,
      vehicleNumber: _vehicleController.text.trim().toUpperCase(),
      vehicleType: _vehicleType,
      startTime: _start,
      endTime: _end,
      pricePerHour: location.pricePerHour,
      totalCharge: _total,
      status: BookingStatus.confirmed,
      createdAt: now,
      isSimulatedDemo: true,
    );
    await bookings.addBooking(booking);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => BookingConfirmationScreen(booking: booking)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final parking = context.watch<ParkingProvider>();
    final location = parking.locationById(widget.location.id) ?? widget.location;
    final allSlots = parking.slotsFor(location.id);
    final typedSlots = allSlots.where((s) => s.type == _vehicleType).toList();
    final visibleSlots = (typedSlots.isNotEmpty ? typedSlots : allSlots)
        .where((s) => s.isAvailable || s.id == _slotId)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Book Parking Slot')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.spacingMD),
              children: [
                const DemoDataBanner(compact: true, message: 'Demo booking only. No real payment or live sensor reservation is made.'),
                const SizedBox(height: AppConstants.spacingMD),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.spacingMD),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(location.name, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text('${location.address}, ${location.area}'),
                      const SizedBox(height: 4),
                      Text('Charge: ${AppConstants.currencySymbol}${location.pricePerHour.toStringAsFixed(0)}/hr (simulated demo)'),
                    ]),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLG),
                const SectionHeader(title: 'Booking Details', subtitle: 'Enter demo details to reserve a simulated slot'),
                const SizedBox(height: AppConstants.spacingSM),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person_outline)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                ),
                const SizedBox(height: AppConstants.spacingMD),
                TextFormField(
                  controller: _vehicleController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'Vehicle number', prefixIcon: Icon(Icons.directions_car_outlined)),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return 'Vehicle number is required';
                    if (value.length < 6) return 'Enter a valid vehicle number';
                    return null;
                  },
                ),
                const SizedBox(height: AppConstants.spacingMD),
                DropdownButtonFormField<VehicleType>(
                  value: _vehicleType,
                  decoration: const InputDecoration(labelText: 'Vehicle type', prefixIcon: Icon(Icons.category_outlined)),
                  items: VehicleType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.label))).toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _vehicleType = v;
                      final typed = parking.slotsFor(location.id).where((s) => s.isAvailable && s.type == v).toList();
                      if (_slotId == null || !typed.any((s) => s.id == _slotId)) {
                        _slotId = typed.isNotEmpty ? typed.first.id : null;
                      }
                    });
                  },
                ),
                const SizedBox(height: AppConstants.spacingMD),
                DropdownButtonFormField<String>(
                  value: visibleSlots.any((s) => s.id == _slotId && s.isAvailable) ? _slotId : null,
                  decoration: const InputDecoration(labelText: 'Available slot (simulated)', prefixIcon: Icon(Icons.local_parking_outlined)),
                  items: visibleSlots
                      .where((s) => s.isAvailable)
                      .map((s) => DropdownMenuItem(value: s.id, child: Text('${s.label} • ${s.type.label} • ${s.floor}')))
                      .toList(),
                  onChanged: (v) => setState(() => _slotId = v),
                  validator: (v) => v == null ? 'Select an available slot' : null,
                ),
                const SizedBox(height: AppConstants.spacingMD),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule_outlined),
                  title: const Text('Start time'),
                  subtitle: Text(_fmtDateTime(_start)),
                  trailing: TextButton(onPressed: _pickStart, child: const Text('Change')),
                ),
                DropdownButtonFormField<int>(
                  value: _durationHours,
                  decoration: const InputDecoration(labelText: 'Duration', prefixIcon: Icon(Icons.timer_outlined)),
                  items: const [1, 2, 3, 4, 6, 8].map((h) => DropdownMenuItem(value: h, child: Text('$h hour${h == 1 ? '' : 's'}'))).toList(),
                  onChanged: (v) => setState(() => _durationHours = v ?? 1),
                ),
                const SizedBox(height: AppConstants.spacingMD),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.spacingMD),
                    child: Row(children: [
                      Expanded(child: Text('Estimated charge (demo)', style: Theme.of(context).textTheme.titleMedium)),
                      Text('${AppConstants.currencySymbol}${_total.toStringAsFixed(0)}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    ]),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLG),
                PrimaryActionButton(
                  label: _saving ? 'Confirming...' : 'Confirm Booking',
                  icon: Icons.check_circle_outline,
                  expand: true,
                  isLoading: _saving,
                  onPressed: (!location.isActive || location.availableSlots <= 0) ? null : _confirm,
                ),
                const SizedBox(height: AppConstants.spacingSM),
                if (!location.isActive || location.availableSlots <= 0)
                  const Text('This location is currently unavailable/full in demo data.', textAlign: TextAlign.center),
                const SizedBox(height: AppConstants.spacingLG),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

