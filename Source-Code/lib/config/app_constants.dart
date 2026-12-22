/// Shared app-wide constants, labels, and layout breakpoints for ParkSpot.
abstract final class AppConstants {
  static const String appName = 'ParkSpot';
  static const String demoBannerTitle = 'Simulated / Demo Data';
  static const String demoBannerMessage =
      'Parking slots, availability, and bookings shown here are demonstration '
      'data stored locally—not live sensor feeds.';

  static const String currencySymbol = '₹';

  // Layout spacing tokens
  static const double spacingXS = 4;
  static const double spacingSM = 8;
  static const double spacingMD = 16;
  static const double spacingLG = 24;
  static const double spacingXL = 32;

  // Responsive breakpoints
  /// Width at which navigation switches from bottom `NavigationBar` to `NavigationRail`.
  static const double wideBreakpoint = 840;

  /// Max readable width for list/form content on wide desktop or web screens.
  static const double maxContentWidth = 1040;
}
