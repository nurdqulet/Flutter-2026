import 'package:flutter/material.dart';

/// The active city filter as a chip; the cross clears it.
class CityFilterRow extends StatelessWidget {
  const CityFilterRow({super.key, required this.city, required this.onClear});

  final String city;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: InputChip(
          avatar: const Icon(Icons.location_city, size: 18),
          label: Text(city),
          onDeleted: onClear,
        ),
      ),
    );
  }
}
