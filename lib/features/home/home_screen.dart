import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../catalogue/catalogue_model.dart';
import '../catalogue/catalogue_screen.dart';
import '../trips/trips_model.dart';
import '../trips/trips_screen.dart';
import 'widgets/trips_badge_icon.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOnce());
  }

  void _loadOnce() {
    if (!mounted) return;
    final catalogue = context.read<CatalogueModel>();
    final trips = context.read<TripsModel>();
    if (catalogue.items.isEmpty && !catalogue.loading) {
      unawaited(catalogue.load());
    }
    if (trips.items.isEmpty && !trips.loading) unawaited(trips.load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [CatalogueScreen(), TripsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public),
            label: 'Countries',
          ),
          const NavigationDestination(
            icon: TripsBadgeIcon(selected: false),
            selectedIcon: TripsBadgeIcon(selected: true),
            label: 'My trips',
          ),
        ],
      ),
    );
  }
}
