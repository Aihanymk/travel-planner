import 'package:flutter/material.dart';

import '../country.dart';

class CountryTile extends StatelessWidget {
  const CountryTile({super.key, required this.country, required this.onTap});

  final Country country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Text(
      country.flag?.emoji ?? '🏳️',
      style: const TextStyle(fontSize: 28),
    ),
    title: Text(country.name),
    subtitle: Text(
      [country.capital, country.region].whereType<String>().join(' · '),
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
