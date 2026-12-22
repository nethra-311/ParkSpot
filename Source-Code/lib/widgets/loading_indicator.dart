import 'package:flutter/material.dart';

import '../config/app_constants.dart';

/// Theme-aware loading indicator usable full-area or inline inside sections.
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({
    super.key,
    this.message,
    this.compact = false,
  });

  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final spinner = SizedBox(
      width: compact ? 20 : 32,
      height: compact ? 20 : 32,
      child: CircularProgressIndicator(
        strokeWidth: compact ? 2.4 : 3.2,
        color: colorScheme.primary,
      ),
    );

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          spinner,
          if (message != null) ...[
            const SizedBox(width: AppConstants.spacingSM),
            Text(
              message!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingLG),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            spinner,
            if (message != null) ...[
              const SizedBox(height: AppConstants.spacingMD),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
