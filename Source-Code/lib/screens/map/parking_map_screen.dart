import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../config/app_constants.dart';
import '../../models/models.dart';
import '../../providers/parking_provider.dart';
import '../../themes/app_colors.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/demo_data_banner.dart';
import '../../widgets/map_marker.dart';
import '../../widgets/parking_search_filter_bar.dart';
import '../../widgets/status_indicator.dart';
import '../location/location_detail_screen.dart';
import '../booking/book_slot_screen.dart';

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
    this.parkingProvider,
    this.locations,
    this.onBookLocation,
    this.tileProvider,
    this.showTileLayer = true,
  });

  final VoidCallback onOpenAvailability;

  /// Shared provider syncing search/filters with the Availability tab.
  final ParkingProvider? parkingProvider;

  /// Optional injected locations when used without [parkingProvider].
  final List<ParkingLocation>? locations;

  /// Optional booking callback (wired to `BookSlotScreen` in Milestone M4).
  final ValueChanged<ParkingLocation>? onBookLocation;

  /// Optional tile provider override (used by widget tests to avoid real
  /// network requests). When null, flutter_map uses its default network provider.
  final TileProvider? tileProvider;

  /// Allows widget tests to disable real OSM tile loading while keeping the
  /// map UI and markers functional. Defaults to true in the real app.
  final bool showTileLayer;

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

  ParkingProvider? _ownedProvider;
  ParkingProvider get _provider => widget.parkingProvider ?? _ownedProvider!;

  String? _selectedLocationId;
  ParkingFilters _lastFilters = ParkingFilters.empty;
  bool _mapReady = false;

  // Tile loading error state
  int _tileErrorCount = 0;
  bool _errorBannerDismissed = false;
  bool _errorStateScheduled = false;
  int _tileLayerRevision = 0;

  @override
  void initState() {
    super.initState();
    if (widget.parkingProvider == null) {
      _ownedProvider = ParkingProvider(initialLocations: widget.locations);
    }
    _lastFilters = _provider.filters;
    _provider.addListener(_onProviderChanged);
  }

  @override
  void didUpdateWidget(covariant ParkingMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.parkingProvider != widget.parkingProvider) {
      (oldWidget.parkingProvider ?? _ownedProvider)
          ?.removeListener(_onProviderChanged);
      if (widget.parkingProvider != null) {
        _ownedProvider?.dispose();
        _ownedProvider = null;
      } else {
        _ownedProvider ??= ParkingProvider(initialLocations: widget.locations);
      }
      _lastFilters = _provider.filters;
      _provider.addListener(_onProviderChanged);
    }
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderChanged);
    _ownedProvider?.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onProviderChanged() {
    final nextFilters = _provider.filters;
    if (nextFilters == _lastFilters) return;
    _lastFilters = nextFilters;

    if (_selectedLocationId != null &&
        !_provider.filteredLocations.any((l) => l.id == _selectedLocationId)) {
      _selectedLocationId = null;
    }

    if (_mapReady && _provider.filteredLocations.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _mapReady) _fitVisibleMarkers();
      });
    }
  }

  List<ParkingLocation> get _visibleLocations => _provider.filteredLocations;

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

  void _recenterToDemoLocation() {
    _mapController.move(kDemoReferenceLocation, 14);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Centered on Coimbatore city center (simulated demo reference location).',
        ),
        duration: Duration(seconds: 2),
      ),
    );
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
          child: SingleChildScrollView(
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
                    Chip(
                      avatar: const Icon(Icons.near_me_outlined, size: 14),
                      label: Text(
                        '${distanceKmFrom(location).toStringAsFixed(1)} km',
                      ),
                      visualDensity: VisualDensity.compact,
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
                                slots: _provider.slotsFor(location.id),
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
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookSlotScreen(location: location),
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
    final provider = _provider;

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final visible = provider.filteredLocations;
        final filters = provider.filters;
        final initialCoords = _coordinatesOf(visible);

        return ColoredBox(
          color: colorScheme.surfaceContainer,
          child: Stack(
            children: [
              // 1. Real OpenStreetMap layer + parking location markers
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  onMapReady: () => _mapReady = true,
                  initialCameraFit: initialCoords.length > 1
                      ? CameraFit.coordinates(
                          coordinates: initialCoords,
                          padding: const EdgeInsets.fromLTRB(56, 170, 56, 110),
                          maxZoom: 15,
                        )
                      : null,
                  initialCenter: initialCoords.isEmpty
                      ? _fallbackCenter
                      : initialCoords.first,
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
                  if (widget.showTileLayer)
                    TileLayer(
                      key: ValueKey<int>(_tileLayerRevision),
                      urlTemplate: _osmTileUrl,
                      userAgentPackageName: _userAgentPackageName,
                      tileProvider: widget.tileProvider,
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

              // 2. Top overlay: demo notice + shared search/filter bar + tile errors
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
                      ParkingSearchFilterBar(
                        provider: provider,
                        overlay: true,
                      ),
                      const SizedBox(height: 6),
                      _AttributionPill(
                        label:
                            '${visible.length} of ${provider.locations.length} demo locations',
                        backgroundColor:
                            colorScheme.surface.withValues(alpha: 0.92),
                        foregroundColor: colorScheme.onSurface,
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
                      icon: Icons.my_location_rounded,
                      tooltip: 'Center on Coimbatore (demo location)',
                      onPressed: _recenterToDemoLocation,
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
                        if (filters.showInactive ||
                            filters.statusFilter == AvailabilityStatus.inactive)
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
                      backgroundColor:
                          colorScheme.surface.withValues(alpha: 0.9),
                      foregroundColor: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),

              // 5. Friendly empty state overlay when search/filters return 0 results
              if (visible.isEmpty)
                Center(
                  child: Card(
                    margin: const EdgeInsets.all(AppConstants.spacingLG),
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.spacingMD),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 340),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 36,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: AppConstants.spacingSM),
                            Text(
                              'No matching parking locations',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              filters.hasSearchQuery
                                  ? 'No sites matched "${filters.trimmedQuery}" with your active filters.'
                                  : 'Try clearing or resetting filters to see all demo locations.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            PrimaryActionButton(
                              label: 'Reset Filters',
                              icon: Icons.refresh_rounded,
                              onPressed: provider.resetFilters,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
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

