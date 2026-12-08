import 'package:flutter/material.dart';

import '../country.dart';

/// The nested objects of a country, one tile each.
class CountryFacts extends StatelessWidget {
  const CountryFacts({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final c = country;
    final density = c.density;
    final lat = c.lat;
    final lng = c.lng;
    final area = c.areaKm2;
    return Column(
      children: [
        _fact(Icons.badge_outlined, 'Official name', c.names.official),
        _fact(Icons.location_city, 'Capital', c.capital ?? '—'),
        _fact(
          Icons.public,
          'Region',
          [c.region, c.subregion].whereType<String>().join(' · '),
        ),
        _fact(Icons.groups_outlined, 'Population', '${c.population ?? '—'}'),
        _fact(
          Icons.square_foot,
          'Area',
          area == null ? '—' : '${area.round()} km²',
        ),
        _fact(
          Icons.density_medium,
          'Density',
          density == null ? '—' : '${density.toStringAsFixed(1)} per km²',
        ),
        _fact(Icons.translate, 'Languages', c.languages.join(', ')),
        _fact(
          Icons.payments_outlined,
          'Currencies',
          [for (final cur in c.currencies) '${cur.name} (${cur.code})'].join(
            ', ',
          ),
        ),
        _fact(
          Icons.my_location,
          'Coordinates',
          lat == null || lng == null ? '—' : '$lat, $lng',
        ),
      ],
    );
  }

  static Widget _fact(IconData icon, String label, String value) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    subtitle: Text(value.isEmpty ? '—' : value),
  );
}
