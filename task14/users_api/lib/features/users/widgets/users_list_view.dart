import 'package:flutter/material.dart';

import '../users_model.dart';
import 'city_filter_row.dart';
import 'empty_view.dart';
import 'offline_banner.dart';
import 'user_list.dart';
import 'users_header.dart';

/// The happy path: banner (if from cache), header, filter, list or empty.
class UsersListView extends StatelessWidget {
  const UsersListView({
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
    final city = this.city;
    final users = model.inCity(city);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (model.fromCache) OfflineBanner(onRetry: model.load),
        UsersHeader(count: users.length),
        if (city != null) CityFilterRow(city: city, onClear: onClearCity),
        Expanded(
          child: users.isEmpty
              ? EmptyView(
                  text: city == null ? 'No users yet' : 'No users in $city',
                )
              : UserList(users: users, onRefresh: model.load),
        ),
      ],
    );
  }
}
