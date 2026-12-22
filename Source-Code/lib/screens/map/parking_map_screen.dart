import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../config/app_constants.dart';
import '../../data/demo_parking_data.dart';
import '../../models/models.dart';
import '../../themes/app_colors.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/map_marker.dart';
import '../../widgets/status_indicator.dart';
import '../location/location_detail_screen.dart';

/// Interactive geographic parking map backed by `flutter_map` and OpenStreetMap.
///
/// Displays demonstration parking locations using their real latitude/longitude
/// coordinates, availability-colored markers, filtering/zoom/fit-bounds controls,
/// and graceful error handling when map tiles cannot be loaded.
///
/// IMPORTANT: All availability figures shown on markers and preview cards are
/// **simulated demo data**, NOT connected to live parking sensors.
class ParkingMapScreen extends StatefulWidget {
  const ParkingMapScreen({
    super.key,
    required this.onOpenAvailability,
    this.locations,
    this.onBookLocation,
  });

  final VoidCallback onOpenAvailability;

  /// Optional injected locations (defaults to [DemoParkingData.buildLocations]).
  final List<ParkingLocation>? locations;

  /// Optional booking callback (wired to `BookSlotScreen` in Milestone M4).
  final ValueChanged<ParkingLocation>? onBookLocation;

  @override
  State<ParkingMapScreen> createState() => _ParkingMapScreenState();
}

class _ParkingMapScreenState extends State<ParkingMapScreen> {
  static const String _osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String _userAgentPackageName = 'com.example.parkspot';
  static const double _minZoom = 5;
  static const double _maxZoom = 18;
  static const double _focusZoom = 14.5;
  static const LatLng _fallbackCenter = LatLng(11.0168, 76.9558);

  final MapController _mapController = MapController();

  late List<ParkingLocation> _allLocations;
  VehicleType? _vehicleFilter;
  bool _showInactive = true;
  String? _selectedLocationId;

  // Tile loading error state
  int _tileErrorCount = 0;
  bool _errorBannerDismissed = false;
  bool _errorStateScheduled = false;
  int _tileLayerRevision = 0;

  @override
  void initState() {
    super.initState();
    _allLocations = widget.locations ?? DemoParkingData.buildLocations();
  }

  @override
  void didUpdateWidget(covariant ParkingMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.locations != null && widget.locations != oldWidget.locations) {
      _allLocations = widget.locations!;
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  List<ParkingLocation> get _visibleLocations {
    return _allLocations.where((loc) {
      if (!_showInactive && !loc.isActive) return false;
      if (_vehicleFilter != null && !loc.vehicleTypes.contains(_vehicleFilter)) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  ParkingLocation? get _selectedLocation {
    if (_selectedLocationId == null) return null;
    for (final loc in _visibleLocations) {
      if (loc.id == _selectedLocationId) return loc;
    }
    return null;
  }

  List<LatLng> _coordinatesOf(List<ParkingLocation> list) =>
      list.map((l) => LatLng(l.latitude, l.longitude)).toList(growable: false);

  void _fitVisibleMarkers() {
    final coords = _coordinatesOf(_visibleLocations);
    if (coords.isEmpty) {
      _mapController.move(_fallbackCenter, 12);
      return;
    }
    if (coords.length == 1) {
      _mapController.move(coords.first, _focusZoom);
      return;
    }
    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: coords,
        padding: const EdgeInsets.fromLTRB(56, 130, 56, 120),
        maxZoom: 15,
      ),
    );
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(_minZoom, _maxZoom);
    _mapController.move(camera.center, nextZoom);
  }

  void _selectLocation(ParkingLocation location) {
    setState(() => _selectedLocationId = location.id);
    final currentZoom = _mapController.camera.zoom;
    final targetZoom = currentZoom < _focusZoom ? _focusZoom : currentZoom;
    _mapController.move(LatLng(location.latitude, location.longitude), targetZoom);
    _showLocationDetailsSheet(location).whenComplete(() {
      if (mounted && _selectedLocationId == location.id) {
        setState(() => _selectedLocationId = null);
      }
    });
  }

  void _handleTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    debugPrint(
      'ParkSpot OSM tile load failed at ${tile.coordinates}: $error',
    );
    if (!mounted || _errorStateScheduled) return;
    _errorStateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _errorStateScheduled = false;
      if (!mounted) return;
      setState(() {
        _tileErrorCount += 1;
        _errorBannerDismissed = false;
      });
    });
  }

  void _retryTiles() {
    setState(() {
      _tileErrorCount = 0;
      _errorBannerDismissed = false;
      _tileLayerRevision += 1;
    });
  }

  void _setVehicleFilter(VehicleType? type) {
    setState(() {
      _vehicleFilter = type;
      if (_selectedLocation == null) _selectedLocationId = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitVisibleMarkers();
    });
  }

  void _toggleInactive() {
    setState(() {
      _showInactive = !_showInactive;
      if (_selectedLocation == null) _selectedLocationId = null;
    });
  }

  Future<void> _showLocationDetailsSheet(ParkingLocation location) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = ParkSpotColors.of(context);
    final status = location.availabilityStatus;
    final statusColor = switch (status) {
      AvailabilityStatus.available => colors.available,
      AvailabilityStatus.limited => colors.limited,
      AvailabilityStatus.full => colors.full,
      AvailabilityStatus.inactive => colorScheme.outline,
    };

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spacingMD,
              0,
              AppConstants.spacingMD,
              AppConstants.spacingLG,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: switch (status) {
                          AvailabilityStatus.available =>
                            colors.availableContainer,
                          AvailabilityStatus.limited => colors.limitedContainer,
                          AvailabilityStatus.full => colors.fullContainer,
                          AvailabilityStatus.inactive =>
                            colorScheme.surfaceContainerHighest,
                        },
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        ParkingMapMarker.iconForStatus(status),
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            location.name,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${location.address}, ${location.area}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: AppConstants.spacingSM,
                  runSpacing: AppConstants.spacingSM,
                  children: [
                    SlotStatusChip(
                      status: _toWidgetStatus(status),
                      label: location.isActive
                          ? '${status.label} · ${location.availableSlots} free'
                          : 'Inactive / Maintenance',
                    ),
                    for (final type in location.vehicleTypes)
                      Chip(
                        label: Text(type.label),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _SheetStatTile(
                      label: 'Available',
                      value: location.isActive
                          ? '${location.availableSlots}'
                          : '—',
                      accent: statusColor,
                    ),
                    const SizedBox(width: 8),
                    _SheetStatTile(
                      label: 'Total Slots',
                      value: '${location.totalSlots}',
                      accent: colorScheme.onSurface,
                    ),
                    const SizedBox(width: 8),
                    _SheetStatTile(
                      label: 'Charge / hr',
                      value:
                          '${AppConstants.currencySymbol}${_formatPrice(location.pricePerHour)}',
                      accent: colorScheme.primary,
                    ),
                  ],
                ),
                if (location.isActive && location.totalSlots > 0) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: location.occupancyRate,
                      minHeight: 7,
                      color: statusColor,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const DemoDataBanner(
                  compact: true,
                  message:
                      'Simulated demo availability — not connected to live parking sensors.',
                ),
                const SizedBox(height: AppConstants.spacingMD),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryActionButton(
                        label: 'View Details',
                        icon: Icons.open_in_new_rounded,
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LocationDetailScreen(
                                location: location,
                                onBookSlot: (_) =>
                                    _handleBookAction(location),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingSM),
                    Expanded(
                      child: PrimaryActionButton(
                        label: location.hasAvailableSlots
                            ? 'Book Slot'
                            : (location.isActive ? 'Full' : 'Unavailable'),
                        icon: location.hasAvailableSlots
                            ? Icons.event_available_outlined
                            : Icons.block_rounded,
                        onPressed: location.hasAvailableSlots
                            ? () {
                                Navigator.of(sheetContext).pop();
                                _handleBookAction(location);
                              }
                            : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleBookAction(ParkingLocation location) {
    if (widget.onBookLocation != null) {
      widget.onBookLocation!(location);
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Demo booking for ${location.name} (${AppConstants.currencySymbol}'
            '${_formatPrice(location.pricePerHour)}/hr) arrives in Milestone M4.',
          ),
        ),
      );
  }

  ParkingStatus _toWidgetStatus(AvailabilityStatus status) => switch (status) {
        AvailabilityStatus.available => ParkingStatus.available,
        AvailabilityStatus.limited => ParkingStatus.limited,
        AvailabilityStatus.full => ParkingStatus.full,
        AvailabilityStatus.inactive => ParkingStatus.inactive,
      };

  String _formatPrice(double price) =>
      price % 1 == 0 ? price.toInt().toString() : price.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = ParkSpotColors.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final visible = _visibleLocations;
    final initialCoords = _coordinatesOf(visible);

    return ColoredBox(
      color: colorScheme.surfaceContainer,
      child: Stack(
        children: [
          // 1. Real OpenStreetMap layer + parking location markers
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCameraFit: initialCoords.length > 1
                  ? CameraFit.coordinates(
                      coordinates: initialCoords,
                      padding: const EdgeInsets.fromLTRB(56, 130, 56, 120),
                      maxZoom: 15,
                    )
                  : null,
              initialCenter:
                  initialCoords.isEmpty ? _fallbackCenter : initialCoords.first,
              initialZoom: 13,
              minZoom: _minZoom,
              maxZoom: _maxZoom,
              backgroundColor: colorScheme.surfaceContainer,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onTap: (_, __) {
                if (_selectedLocationId != null) {
                  setState(() => _selectedLocationId = null);
                }
              },
            ),
            children: [
              TileLayer(
                key: ValueKey<int>(_tileLayerRevision),
                urlTemplate: _osmTileUrl,
                userAgentPackageName: _userAgentPackageName,
                maxNativeZoom: 19,
                errorTileCallback: _handleTileError,
                tileBuilder: isDark
                    ? (context, tileWidget, tile) => ColorFiltered(
                          colorFilter: ColorFilter.mode(
                            Colors.black.withValues(alpha: 0.16),
                            BlendMode.darken,
                          ),
                          child: tileWidget,
                        )
                    : null,
              ),
              MarkerLayer(
                markers: [
                  for (final location in visible)
                    Marker(
                      point: LatLng(location.latitude, location.longitude),
                      width: 68,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: ParkingMapMarker(
                        locationName: location.name,
                        availableSlots: location.availableSlots,
                        totalSlots: location.totalSlots,
                        isActive: location.isActive,
                        isSelected: location.id == _selectedLocationId,
                        onTap: () => _selectLocation(location),
                      ),
                    ),
                ],
              ),
            ],
          ),

          // 2. Top overlay: simulated data notice + filter chips + optional error banner
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacingMD,
                AppConstants.spacingSM,
                AppConstants.spacingMD,
                0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DemoDataBanner(
                    compact: true,
                    message:
                        'Map shows demo sites; slot availability is simulated, not live sensors.',
                  ),
                  const SizedBox(height: AppConstants.spacingSM),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(
                          label: 'All (${_allLocations.length})',
                          selected: _vehicleFilter == null,
                          onSelected: () => _setVehicleFilter(null),
                        ),
                        const SizedBox(width: 6),
                        for (final type in VehicleType.values) ...[
                          _buildFilterChip(
                            label: type.label,
                            selected: _vehicleFilter == type,
                            onSelected: () => _setVehicleFilter(
                              _vehicleFilter == type ? null : type,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        FilterChip(
                          label: const Text('Inactive'),
                          selected: _showInactive,
                          onSelected: (_) => _toggleInactive(),
                        ),
                      ],
                    ),
                  ),
                  if (_tileErrorCount > 0 && !_errorBannerDismissed) ...[
                    const SizedBox(height: AppConstants.spacingSM),
                    _TileErrorBanner(
                      onRetry: _retryTiles,
                      onDismiss: () =>
                          setState(() => _errorBannerDismissed = true),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 3. Right-side map controls (zoom in, zoom out, fit all markers)
          Positioned(
            right: AppConstants.spacingMD,
            bottom: 54,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MapControlButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Zoom in',
                  onPressed: () => _zoomBy(1),
                ),
                const SizedBox(height: AppConstants.spacingSM),
                _MapControlButton(
                  icon: Icons.remove_rounded,
                  tooltip: 'Zoom out',
                  onPressed: () => _zoomBy(-1),
                ),
                const SizedBox(height: AppConstants.spacingSM),
                _MapControlButton(
                  icon: Icons.center_focus_strong_rounded,
                  tooltip: 'Fit all parking locations',
                  onPressed: _fitVisibleMarkers,
                ),
              ],
            ),
          ),

          // 4. Bottom-left legend (color + icon) + OpenStreetMap attribution
          Positioned(
            left: AppConstants.spacingMD,
            right: 76,
            bottom: AppConstants.spacingMD,
            child: Wrap(
              spacing: AppConstants.spacingSM,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _LegendPill(
                  children: [
                    _LegendItem(
                      color: colors.available,
                      icon: ParkingMapMarker.iconForStatus(
                        AvailabilityStatus.available,
                      ),
                      label: 'Available',
                    ),
                    _LegendItem(
                      color: colors.limited,
                      icon: ParkingMapMarker.iconForStatus(
                        AvailabilityStatus.limited,
                      ),
                      label: 'Limited',
                    ),
                    _LegendItem(
                      color: colors.full,
                      icon: ParkingMapMarker.iconForStatus(
                        AvailabilityStatus.full,
                      ),
                      label: 'Full',
                    ),
                    if (_showInactive)
                      _LegendItem(
                        color: colorScheme.outline,
                        icon: ParkingMapMarker.iconForStatus(
                          AvailabilityStatus.inactive,
                        ),
                        label: 'Inactive',
                      ),
                  ],
                ),
                _AttributionPill(
                  label: '© OpenStreetMap contributors',
                  backgroundColor: colorScheme.surface.withValues(alpha: 0.9),
                  foregroundColor: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),

          // 6. Empty filter state overlay
          if (visible.isEmpty)
            Center(
              child: Card(
                margin: const EdgeInsets.all(AppConstants.spacingLG),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingMD),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_off_outlined,
                        size: 32,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: AppConstants.spacingSM),
                      Text(
                        'No matching locations',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try clearing the vehicle filter to view all demo sites.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => _setVehicleFilter(null),
                        child: const Text('Show All Locations'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surface.withValues(alpha: 0.94),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: colorScheme.onSurface),
      ),
    );
  }
}

class _TileErrorBanner extends StatelessWidget {
  const _TileErrorBanner({
    required this.onRetry,
    required this.onDismiss,
  });

  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.error.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: AppConstants.spacingSM),
          Expanded(
            child: Text(
              'OpenStreetMap tiles could not load. Demo markers stay visible.',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onErrorContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.onErrorContainer,
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('Retry'),
          ),
          IconButton(
            tooltip: 'Dismiss',
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
            icon: Icon(
              Icons.close_rounded,
              size: 16,
              color: colorScheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendPill extends StatelessWidget {
  const _LegendPill({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 4,
        children: children,
      ),
    );
  }
}

class _SheetStatTile extends StatelessWidget {
  const _SheetStatTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.icon,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 3),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _AttributionPill extends StatelessWidget {
  const _AttributionPill({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foregroundColor,
            ),
      ),
    );
  }
}
