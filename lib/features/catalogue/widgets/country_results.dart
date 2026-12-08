import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../country.dart';
import 'country_card.dart';
import 'country_tile.dart';

/// A list on a phone, a grid from 600 px.
class CountryResults extends StatelessWidget {
  const CountryResults({super.key, required this.countries});

  final List<Country> countries;

  void _open(BuildContext context, Country country) =>
      Navigator.of(context).pushNamed(Routes.countryDetail, arguments: country);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 1.2,
            ),
            itemCount: countries.length,
            itemBuilder: (context, i) => CountryCard(
              country: countries[i],
              onTap: () => _open(context, countries[i]),
            ),
          );
        }
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: countries.length,
          itemBuilder: (context, i) => CountryTile(
            country: countries[i],
            onTap: () => _open(context, countries[i]),
          ),
        );
      },
    );
  }
}
