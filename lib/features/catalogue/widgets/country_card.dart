import 'package:flutter/material.dart';

import '../country.dart';

class CountryCard extends StatelessWidget {
  const CountryCard({super.key, required this.country, required this.onTap});

  final Country country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                country.flag?.emoji ?? '🏳️',
                style: const TextStyle(fontSize: 36),
              ),
              const Spacer(),
              Text(country.name, style: theme.textTheme.titleMedium),
              Text(country.capital ?? country.region),
            ],
          ),
        ),
      ),
    );
  }
}
