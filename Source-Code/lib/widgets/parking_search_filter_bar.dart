import 'package:flutter/material.dart';

import '../config/app_constants.dart';
import '../models/models.dart';
import '../providers/parking_provider.dart';
import '../themes/app_colors.dart';
import 'app_buttons.dart';

/// Reusable search input + filter button + removable active-filter chips shared
/// across the Map and Availability screens.
class ParkingSearchFilterBar extends StatefulWidget {
  const ParkingSearchFilterBar({
    super.key,
    required this.provider,
    this.overlay = false,
  });

  final ParkingProvider provider;

  /// When `true`, wraps the bar in elevated translucent styling suitable for
  /// overlaying on top of the OpenStreetMap canvas.
  final bool overlay;

  @override
  State<ParkingSearchFilterBar> createState() => _ParkingSearchFilterBarState();
}

class _ParkingSearchFilterBarState extends State<ParkingSearchFilterBar> {
  static const List<double> _pricePresets = <double>[20, 30, 40, 50];
  static const List<double> _distancePresets = <double>[2, 5, 10];

  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.provider.filters.searchQuery,
    );
    widget.provider.addListener(_syncController);
  }

  @override
  void didUpdateWidget(covariant ParkingSearchFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.provider != widget.provider) {
      oldWidget.provider.removeListener(_syncController);
      widget.provider.addListener(_syncController);
      _syncController();
    }
  }

  @override
  void dispose() {
    widget.provider.removeListener(_syncController);
    _searchController.dispose();
    super.dispose();
  }

  void _syncController() {
    final target = widget.provider.filters.searchQuery;
    if (_searchController.text != target) {
      _searchController.value = TextEditingValue(
        text: target,
        selection: TextSelection.collapsed(offset: target.length),
      );
    }
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _ParkingFilterSheet(
        provider: widget.provider,
        pricePresets: _pricePresets,
        distancePresets: _distancePresets,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filters = widget.provider.filters;
    final activeCount = filters.activeFilterCount;

    final searchRow = Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: widget.provider.setSearchQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search by name, address, or area...',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: widget.overlay,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: widget.overlay ? 10 : 12,
              ),
              fillColor: widget.overlay
                  ? colorScheme.surface.withValues(alpha: 0.96)
                  : null,
              suffixIcon: filters.hasSearchQuery
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => widget.provider.setSearchQuery(''),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(width: AppConstants.spacingSM),
        Material(
          color: activeCount > 0
              ? colorScheme.primaryContainer
              : (widget.overlay
                  ? colorScheme.surface.withValues(alpha: 0.96)
                  : colorScheme.surfaceContainerLowest),
          elevation: widget.overlay ? 1 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: activeCount > 0
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
            ),
          ),
          child: IconButton(
            tooltip: 'Filters and sort',
            onPressed: _openFilterSheet,
            icon: Badge(
              isLabelVisible: activeCount > 0,
              label: Text('$activeCount'),
              child: Icon(
                Icons.tune_rounded,
                color: activeCount > 0
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );

    final activeChips = _buildActiveChips(context, filters);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        searchRow,
        if (activeChips.isNotEmpty) ...[
          const SizedBox(height: AppConstants.spacingSM),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < activeChips.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  activeChips[i],
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _buildActiveChips(BuildContext context, ParkingFilters filters) {
    final p = widget.provider;
    final chips = <Widget>[];
    final chipBg = widget.overlay
        ? Theme.of(context).colorScheme.surface.withValues(alpha: 0.94)
        : null;

    if (filters.statusFilter != null) {
      chips.add(
        InputChip(
          backgroundColor: chipBg,
          label: Text(filters.statusFilter!.label),
          onDeleted: () => p.setStatusFilter(null),
        ),
      );
    }

    if (filters.maxPricePerHour != null) {
      final price = filters.maxPricePerHour!.toInt();
      chips.add(
        InputChip(
          backgroundColor: chipBg,
          label: Text('≤ ${AppConstants.currencySymbol}$price/hr'),
          onDeleted: () => p.setMaxPrice(null),
        ),
      );
    }

    if (filters.maxDistanceKm != null) {
      final km = filters.maxDistanceKm!.toInt();
      chips.add(
        InputChip(
          backgroundColor: chipBg,
          label: Text('≤ $km km'),
          onDeleted: () => p.setMaxDistanceKm(null),
        ),
      );
    }

    if (filters.vehicleType != null) {
      chips.add(
        InputChip(
          backgroundColor: chipBg,
          label: Text(filters.vehicleType!.label),
          onDeleted: () => p.setVehicleType(null),
        ),
      );
    }

    if (filters.area != null && filters.area!.isNotEmpty) {
      chips.add(
        InputChip(
          backgroundColor: chipBg,
          label: Text(filters.area!),
          onDeleted: () => p.setArea(null),
        ),
      );
    }

    if (filters.amenity != null && filters.amenity!.isNotEmpty) {
      chips.add(
        InputChip(
          backgroundColor: chipBg,
          label: Text(filters.amenity!),
          onDeleted: () => p.setAmenity(null),
        ),
      );
    }

    if (!filters.showInactive) {
      chips.add(
        InputChip(
          backgroundColor: chipBg,
          label: const Text('Active only'),
          onDeleted: () => p.setShowInactive(true),
        ),
      );
    }

    if (filters.sortBy != ParkingSortOption.defaultOrder) {
      chips.add(
        InputChip(
          backgroundColor: chipBg,
          label: Text('Sort: ${filters.sortBy.label}'),
          onDeleted: () => p.setSortBy(ParkingSortOption.defaultOrder),
        ),
      );
    }

    if (filters.hasActiveFilters) {
      chips.add(
        ActionChip(
          backgroundColor: chipBg,
          avatar: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('Reset All'),
          onPressed: p.resetFilters,
        ),
      );
    }

    return chips;
  }
}

class _ParkingFilterSheet extends StatelessWidget {
  const _ParkingFilterSheet({
    required this.provider,
    required this.pricePresets,
    required this.distancePresets,
  });

  final ParkingProvider provider;
  final List<double> pricePresets;
  final List<double> distancePresets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ParkSpotColors.of(context);

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final filters = provider.filters;
        final areas = provider.availableAreas;
        final amenities = provider.availableAmenities;
        final matchCount = provider.filteredLocations.length;
        final totalCount = provider.locations.length;

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            return SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingMD,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Filter & Sort Parking',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        Text(
                          '$matchCount of $totalCount',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingSM),
                  const Divider(),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(AppConstants.spacingMD),
                      children: [
                        Text(
                          'Availability Status (Simulated)',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppConstants.spacingSM),
                        Wrap(
                          spacing: AppConstants.spacingSM,
                          runSpacing: AppConstants.spacingSM,
                          children: [
                            ChoiceChip(
                              label: const Text('Any'),
                              selected: filters.statusFilter == null,
                              onSelected: (_) => provider.setStatusFilter(null),
                            ),
                            for (final status in AvailabilityStatus.values)
                              ChoiceChip(
                                avatar: Icon(
                                  Icons.circle,
                                  size: 10,
                                  color: switch (status) {
                                    AvailabilityStatus.available =>
                                      colors.available,
                                    AvailabilityStatus.limited => colors.limited,
                                    AvailabilityStatus.full => colors.full,
                                    AvailabilityStatus.inactive =>
                                      theme.colorScheme.outline,
                                  },
                                ),
                                label: Text(status.label),
                                selected: filters.statusFilter == status,
                                onSelected: (_) => provider.setStatusFilter(
                                  filters.statusFilter == status ? null : status,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacingLG),
                        Text(
                          'Maximum Charge per Hour',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppConstants.spacingSM),
                        Wrap(
                          spacing: AppConstants.spacingSM,
                          runSpacing: AppConstants.spacingSM,
                          children: [
                            ChoiceChip(
                              label: const Text('Any Price'),
                              selected: filters.maxPricePerHour == null,
                              onSelected: (_) => provider.setMaxPrice(null),
                            ),
                            for (final price in pricePresets)
                              ChoiceChip(
                                label: Text(
                                  '≤ ${AppConstants.currencySymbol}${price.toInt()}/hr',
                                ),
                                selected: filters.maxPricePerHour == price,
                                onSelected: (_) => provider.setMaxPrice(
                                  filters.maxPricePerHour == price
                                      ? null
                                      : price,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacingLG),
                        Text(
                          'Maximum Distance (from Coimbatore Center)',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppConstants.spacingSM),
                        Wrap(
                          spacing: AppConstants.spacingSM,
                          runSpacing: AppConstants.spacingSM,
                          children: [
                            ChoiceChip(
                              label: const Text('Any Distance'),
                              selected: filters.maxDistanceKm == null,
                              onSelected: (_) => provider.setMaxDistanceKm(null),
                            ),
                            for (final km in distancePresets)
                              ChoiceChip(
                                label: Text('≤ ${km.toInt()} km'),
                                selected: filters.maxDistanceKm == km,
                                onSelected: (_) => provider.setMaxDistanceKm(
                                  filters.maxDistanceKm == km ? null : km,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacingLG),
                        Text('Vehicle Type', style: theme.textTheme.titleSmall),
                        const SizedBox(height: AppConstants.spacingSM),
                        Wrap(
                          spacing: AppConstants.spacingSM,
                          runSpacing: AppConstants.spacingSM,
                          children: [
                            ChoiceChip(
                              label: const Text('All'),
                              selected: filters.vehicleType == null,
                              onSelected: (_) => provider.setVehicleType(null),
                            ),
                            for (final type in VehicleType.values)
                              ChoiceChip(
                                label: Text(type.label),
                                selected: filters.vehicleType == type,
                                onSelected: (_) => provider.setVehicleType(
                                  filters.vehicleType == type ? null : type,
                                ),
                              ),
                          ],
                        ),
                        if (areas.isNotEmpty) ...[
                          const SizedBox(height: AppConstants.spacingLG),
                          Text('Area', style: theme.textTheme.titleSmall),
                          const SizedBox(height: AppConstants.spacingSM),
                          Wrap(
                            spacing: AppConstants.spacingSM,
                            runSpacing: AppConstants.spacingSM,
                            children: [
                              ChoiceChip(
                                label: const Text('All Areas'),
                                selected: filters.area == null,
                                onSelected: (_) => provider.setArea(null),
                              ),
                              for (final area in areas)
                                ChoiceChip(
                                  label: Text(area),
                                  selected: filters.area == area,
                                  onSelected: (_) => provider.setArea(
                                    filters.area == area ? null : area,
                                  ),
                                ),
                            ],
                          ),
                        ],
                        if (amenities.isNotEmpty) ...[
                          const SizedBox(height: AppConstants.spacingLG),
                          Text('Amenity', style: theme.textTheme.titleSmall),
                          const SizedBox(height: AppConstants.spacingSM),
                          Wrap(
                            spacing: AppConstants.spacingSM,
                            runSpacing: AppConstants.spacingSM,
                            children: [
                              ChoiceChip(
                                label: const Text('Any Amenity'),
                                selected: filters.amenity == null,
                                onSelected: (_) => provider.setAmenity(null),
                              ),
                              for (final amenity in amenities)
                                ChoiceChip(
                                  label: Text(amenity),
                                  selected: filters.amenity == amenity,
                                  onSelected: (_) => provider.setAmenity(
                                    filters.amenity == amenity ? null : amenity,
                                  ),
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppConstants.spacingLG),
                        Text('Sort By', style: theme.textTheme.titleSmall),
                        const SizedBox(height: AppConstants.spacingSM),
                        Wrap(
                          spacing: AppConstants.spacingSM,
                          runSpacing: AppConstants.spacingSM,
                          children: [
                            for (final option in ParkingSortOption.values)
                              ChoiceChip(
                                label: Text(option.label),
                                selected: filters.sortBy == option,
                                onSelected: (_) => provider.setSortBy(option),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacingMD),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Show inactive locations'),
                          subtitle: const Text(
                            'Include maintenance / closed demo sites',
                          ),
                          value: filters.showInactive,
                          onChanged: provider.setShowInactive,
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.all(AppConstants.spacingMD),
                    child: Row(
                      children: [
                        Expanded(
                          child: SecondaryActionButton(
                            label: 'Reset Filters',
                            icon: Icons.refresh_rounded,
                            onPressed: filters.hasActiveFilters
                                ? provider.resetFilters
                                : null,
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingSM),
                        Expanded(
                          child: PrimaryActionButton(
                            label: 'Show $matchCount Results',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
