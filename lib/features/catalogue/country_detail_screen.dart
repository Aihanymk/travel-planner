import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes.dart';
import '../trips/trip.dart';
import '../trips/trip_form_args.dart';
import 'country.dart';
import 'country_detail_model.dart';
import 'widgets/country_facts.dart';

class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key});

  Future<void> _open(BuildContext context, String? url) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = url == null ? null : Uri.tryParse(url);
    var opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } on PlatformException {
        opened = false;
      }
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No app can open this link')),
      );
    }
  }

  Future<void> _addTrip(BuildContext context, Country country) async {
    final saved = await Navigator.of(context).pushNamed<Trip>(
      Routes.tripForm,
      arguments: TripFormArgs.newFor(country.code, country.name),
    );
    if (!context.mounted) return;
    if (saved == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Trip to ${saved.countryName} saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<CountryDetailModel>();
    final c = m.country;
    return Scaffold(
      appBar: AppBar(title: Text(c.name)),
      body: ListView(
        children: [
          if (m.loading) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              c.flag?.emoji ?? '🏳️',
              style: const TextStyle(fontSize: 72),
              textAlign: TextAlign.center,
            ),
          ),
          CountryFacts(country: c),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _open(context, c.mapsUrl),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Map'),
              ),
              OutlinedButton.icon(
                onPressed: () => _open(context, c.wikipediaUrl),
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('Wikipedia'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: () => _addTrip(context, c),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Add to my trips'),
            ),
          ),
        ],
      ),
    );
  }
}
