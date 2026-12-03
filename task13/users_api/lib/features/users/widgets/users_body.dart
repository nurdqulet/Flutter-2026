import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../users_model.dart';
import 'error_view.dart';
import 'loading_view.dart';
import 'users_list_view.dart';

/// Picks one view for the model's state: loading, an error or the list.
class UsersBody extends StatelessWidget {
  const UsersBody({
    super.key,
    required this.model,
    required this.city,
    required this.onClearCity,
  });

  final UsersModel model;
  final String? city;
  final VoidCallback onClearCity;

  @override
  Widget build(BuildContext context) {
    final m = model;
    // first load: a spinner. While refreshing, the list stays on screen.
    if (m.loading && m.items.isEmpty) return const LoadingView();

    // exhaustive: ApiException is sealed, so there is no default
    return switch (m.error) {
      null => UsersListView(model: m, city: city, onClearCity: onClearCity),
      NoConnectionException() => ErrorView(
        text: 'No connection',
        onRetry: m.load,
      ),
      NotFoundException() || UnauthorizedException() => ErrorView(
        text: 'Not found or not allowed',
        onRetry: m.load,
      ),
      ServerException(:final status) => ErrorView(
        text: 'Server error $status',
        onRetry: m.load,
      ),
      BadResponseException() => const ErrorView(
        text: 'We could not read the answer',
      ),
    };
  }
}
