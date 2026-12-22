import 'package:flutter/material.dart';

/// Brand, surface, and semantic availability color tokens for ParkSpot.
///
/// Colors are coordinated for Material 3 light and dark modes so parking
/// status indicators remain legible against either background.
abstract final class AppColors {
  /// Primary brand seed (parking blue) matching the implementation plan.
  static const Color seed = Color(0xFF1565C0);

  // Brand accents
  static const Color brandLight = Color(0xFF1565C0);
  static const Color brandDark = Color(0xFF90CAF9);

  // Semantic availability statuses — light mode
  static const Color availableLight = Color(0xFF1B7F4B);
  static const Color availableContainerLight = Color(0xFFD9F3E4);
  static const Color onAvailableContainerLight = Color(0xFF0A3820);

  static const Color limitedLight = Color(0xFFB26A00);
  static const Color limitedContainerLight = Color(0xFFFFEBC2);
  static const Color onLimitedContainerLight = Color(0xFF472700);

  static const Color fullLight = Color(0xFFC62828);
  static const Color fullContainerLight = Color(0xFFFFDAD6);
  static const Color onFullContainerLight = Color(0xFF410002);

  static const Color infoBannerLight = Color(0xFFE6F0FA);
  static const Color onInfoBannerLight = Color(0xFF0D3B66);

  // Semantic availability statuses — dark mode
  static const Color availableDark = Color(0xFF6BD99B);
  static const Color availableContainerDark = Color(0xFF114B2C);
  static const Color onAvailableContainerDark = Color(0xFFC8F7DC);

  static const Color limitedDark = Color(0xFFFFC25C);
  static const Color limitedContainerDark = Color(0xFF5A3700);
  static const Color onLimitedContainerDark = Color(0xFFFFE7B8);

  static const Color fullDark = Color(0xFFFF8A80);
  static const Color fullContainerDark = Color(0xFF690005);
  static const Color onFullContainerDark = Color(0xFFFFDAD6);

  static const Color infoBannerDark = Color(0xFF14314F);
  static const Color onInfoBannerDark = Color(0xFFD1E6FF);

  // Surface tint / subtle neutral anchors
  static const Color lightCanvas = Color(0xFFF6F8FC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightOutline = Color(0xFFD5DCE6);

  static const Color darkCanvas = Color(0xFF0E141B);
  static const Color darkCard = Color(0xFF161F2A);
  static const Color darkOutline = Color(0xFF2B3746);
}

/// Theme extension exposing ParkSpot-specific semantic colors for both
/// light and dark themes via `ParkSpotColors.of(context)`.
@immutable
class ParkSpotColors extends ThemeExtension<ParkSpotColors> {
  const ParkSpotColors({
    required this.available,
    required this.availableContainer,
    required this.onAvailableContainer,
    required this.limited,
    required this.limitedContainer,
    required this.onLimitedContainer,
    required this.full,
    required this.fullContainer,
    required this.onFullContainer,
    required this.demoBannerBackground,
    required this.demoBannerForeground,
  });

  final Color available;
  final Color availableContainer;
  final Color onAvailableContainer;

  final Color limited;
  final Color limitedContainer;
  final Color onLimitedContainer;

  final Color full;
  final Color fullContainer;
  final Color onFullContainer;

  final Color demoBannerBackground;
  final Color demoBannerForeground;

  static const ParkSpotColors light = ParkSpotColors(
    available: AppColors.availableLight,
    availableContainer: AppColors.availableContainerLight,
    onAvailableContainer: AppColors.onAvailableContainerLight,
    limited: AppColors.limitedLight,
    limitedContainer: AppColors.limitedContainerLight,
    onLimitedContainer: AppColors.onLimitedContainerLight,
    full: AppColors.fullLight,
    fullContainer: AppColors.fullContainerLight,
    onFullContainer: AppColors.onFullContainerLight,
    demoBannerBackground: AppColors.infoBannerLight,
    demoBannerForeground: AppColors.onInfoBannerLight,
  );

  static const ParkSpotColors dark = ParkSpotColors(
    available: AppColors.availableDark,
    availableContainer: AppColors.availableContainerDark,
    onAvailableContainer: AppColors.onAvailableContainerDark,
    limited: AppColors.limitedDark,
    limitedContainer: AppColors.limitedContainerDark,
    onLimitedContainer: AppColors.onLimitedContainerDark,
    full: AppColors.fullDark,
    fullContainer: AppColors.fullContainerDark,
    onFullContainer: AppColors.onFullContainerDark,
    demoBannerBackground: AppColors.infoBannerDark,
    demoBannerForeground: AppColors.onInfoBannerDark,
  );

  /// Convenience accessor with safe fallback to [light] or [dark] by brightness.
  static ParkSpotColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<ParkSpotColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  /// Helper mapping free/total ratio to a foreground status color.
  Color statusColor(int availableSlots, int totalSlots) {
    if (totalSlots <= 0 || availableSlots <= 0) return full;
    final ratio = availableSlots / totalSlots;
    return ratio <= 0.25 ? limited : available;
  }

  /// Helper mapping free/total ratio to a container status color.
  Color statusContainerColor(int availableSlots, int totalSlots) {
    if (totalSlots <= 0 || availableSlots <= 0) return fullContainer;
    final ratio = availableSlots / totalSlots;
    return ratio <= 0.25 ? limitedContainer : availableContainer;
  }

  /// Helper mapping free/total ratio to an accessible foreground on container.
  Color onStatusContainerColor(int availableSlots, int totalSlots) {
    if (totalSlots <= 0 || availableSlots <= 0) return onFullContainer;
    final ratio = availableSlots / totalSlots;
    return ratio <= 0.25 ? onLimitedContainer : onAvailableContainer;
  }

  @override
  ParkSpotColors copyWith({
    Color? available,
    Color? availableContainer,
    Color? onAvailableContainer,
    Color? limited,
    Color? limitedContainer,
    Color? onLimitedContainer,
    Color? full,
    Color? fullContainer,
    Color? onFullContainer,
    Color? demoBannerBackground,
    Color? demoBannerForeground,
  }) {
    return ParkSpotColors(
      available: available ?? this.available,
      availableContainer: availableContainer ?? this.availableContainer,
      onAvailableContainer: onAvailableContainer ?? this.onAvailableContainer,
      limited: limited ?? this.limited,
      limitedContainer: limitedContainer ?? this.limitedContainer,
      onLimitedContainer: onLimitedContainer ?? this.onLimitedContainer,
      full: full ?? this.full,
      fullContainer: fullContainer ?? this.fullContainer,
      onFullContainer: onFullContainer ?? this.onFullContainer,
      demoBannerBackground: demoBannerBackground ?? this.demoBannerBackground,
      demoBannerForeground: demoBannerForeground ?? this.demoBannerForeground,
    );
  }

  @override
  ParkSpotColors lerp(ThemeExtension<ParkSpotColors>? other, double t) {
    if (other is! ParkSpotColors) return this;
    return ParkSpotColors(
      available: Color.lerp(available, other.available, t) ?? available,
      availableContainer:
          Color.lerp(availableContainer, other.availableContainer, t) ??
              availableContainer,
      onAvailableContainer:
          Color.lerp(onAvailableContainer, other.onAvailableContainer, t) ??
              onAvailableContainer,
      limited: Color.lerp(limited, other.limited, t) ?? limited,
      limitedContainer:
          Color.lerp(limitedContainer, other.limitedContainer, t) ??
              limitedContainer,
      onLimitedContainer:
          Color.lerp(onLimitedContainer, other.onLimitedContainer, t) ??
              onLimitedContainer,
      full: Color.lerp(full, other.full, t) ?? full,
      fullContainer:
          Color.lerp(fullContainer, other.fullContainer, t) ?? fullContainer,
      onFullContainer:
          Color.lerp(onFullContainer, other.onFullContainer, t) ??
              onFullContainer,
      demoBannerBackground:
          Color.lerp(demoBannerBackground, other.demoBannerBackground, t) ??
              demoBannerBackground,
      demoBannerForeground:
          Color.lerp(demoBannerForeground, other.demoBannerForeground, t) ??
              demoBannerForeground,
    );
  }
}
