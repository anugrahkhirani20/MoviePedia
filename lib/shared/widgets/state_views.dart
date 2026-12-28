import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.error,
    this.onRetry,
    this.showTokenAction = true,
  });

  final Object error;
  final VoidCallback? onRetry;
  final bool showTokenAction;

  @override
  Widget build(BuildContext context) {
    final apiError = error is ApiException ? error as ApiException : null;
    final message = apiError?.message ??
        'Unable to load data right now. Please try again.';
    final isAuthIssue = apiError?.isAuthIssue ?? false;
    final icon = switch (apiError?.type) {
      ApiErrorType.noInternet => Icons.wifi_off_rounded,
      ApiErrorType.timeout => Icons.timer_off_outlined,
      ApiErrorType.missingToken || ApiErrorType.unauthorized =>
        Icons.key_off_rounded,
      ApiErrorType.rateLimited => Icons.speed_rounded,
      ApiErrorType.notFound => Icons.search_off_rounded,
      _ => Icons.error_outline_rounded,
    };

    final title = switch (apiError?.type) {
      ApiErrorType.noInternet => 'No Internet Connection',
      ApiErrorType.timeout => 'Connection Timed Out',
      ApiErrorType.missingToken => 'TMDB Token Required',
      ApiErrorType.unauthorized => 'Invalid TMDB Token',
      ApiErrorType.rateLimited => 'Rate Limit Reached',
      ApiErrorType.notFound => 'Not Found',
      _ => 'Something Went Wrong',
    };

    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: (isAuthIssue ? AppColors.secondary : AppColors.error)
                    .withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 38,
                color: isAuthIssue ? AppColors.secondary : AppColors.error,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                if (onRetry != null)
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 19),
                    label: const Text('Try Again'),
                  ),
                if (isAuthIssue && showTokenAction)
                  OutlinedButton.icon(
                    onPressed: () => context.go('/profile?setupToken=1'),
                    icon: const Icon(Icons.vpn_key_outlined, size: 18),
                    label: const Text('Configure Token'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
