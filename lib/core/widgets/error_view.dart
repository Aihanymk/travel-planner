import 'package:flutter/material.dart';

import '../api/api_exception.dart';

/// One exhaustive switch over the sealed ApiException: a new subclass does not
/// compile until it has an icon and a title here.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (icon, title) = switch (error) {
      NoConnectionException() => (Icons.wifi_off, 'No connection'),
      UnauthorizedException() => (Icons.lock_outline, 'Please sign in again'),
      NotFoundException() => (Icons.search_off, 'Not found'),
      ClientErrorException(:final status) => (
        Icons.block,
        'Request rejected ($status)',
      ),
      ServerException(:final status) => (
        Icons.cloud_off,
        'Server error ($status)',
      ),
      BadResponseException() => (Icons.error_outline, 'Unexpected data'),
    };
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(error.message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
