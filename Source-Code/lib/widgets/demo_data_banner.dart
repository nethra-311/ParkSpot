import 'package:flutter/material.dart';

import '../config/app_constants.dart';
import '../themes/app_colors.dart';

/// Persistent banner clearly labelling simulated/demonstration parking data.
class DemoDataBanner extends StatelessWidget {
  const DemoDataBanner({
    super.key,
    this.message = AppConstants.demoBannerMessage,
    this.compact = false,
  });

  final String message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ParkSpotColors.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.spacingMD,
        vertical: compact ? AppConstants.spacingSM : 12,
      ),
      decoration: BoxDecoration(
        color: colors.demoBannerBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.demoBannerForeground.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: compact ? 18 : 20,
            color: colors.demoBannerForeground,
          ),
          const SizedBox(width: AppConstants.spacingSM),
          Expanded(
            child: compact
                ? Text(
                    '${AppConstants.demoBannerTitle} — $message',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.demoBannerForeground,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.demoBannerTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.demoBannerForeground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        message,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.demoBannerForeground
                              .withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
