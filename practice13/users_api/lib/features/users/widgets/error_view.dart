import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (error) {
      NoConnectionException() => (
        Icons.wifi_off,
        'Offline and nothing saved yet',
      ),
      ServerException(:final status) => (
        Icons.error_outline,
        'Server error: $status',
      ),
      NotFoundException() ||
      UnauthorizedException() => (Icons.error_outline, 'Request failed'),
      BadResponseException() => (
        Icons.error_outline,
        'Invalid response from server',
      ),
    };

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 60),
          const SizedBox(height: 16),
          Text(text),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
