import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'features/auth/login_screen.dart';
import 'features/catalogue/countries_repository.dart';
import 'features/catalogue/country.dart';
import 'features/catalogue/country_detail_model.dart';
import 'features/catalogue/country_detail_screen.dart';
import 'features/home/home_screen.dart';
import 'features/settings/about_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/settings/settings_screen.dart';
import 'features/trips/trip.dart';
import 'features/trips/trip_form_args.dart';
import 'features/trips/trip_form_screen.dart';

class App extends StatelessWidget {
  const App({super.key, required this.signedIn});

  /// Decided once in main() from the token in secure storage.
  final bool signedIn;

  static Route<dynamic>? _route(RouteSettings settings) =>
      switch (settings.name) {
        Routes.home => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomeScreen(),
        ),
        Routes.login => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginScreen(),
        ),
        Routes.countryDetail => MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => ChangeNotifierProvider(
            create: (_) {
              final model = CountryDetailModel(
                context.read<CountriesRepository>(),
                settings.arguments as Country,
              );
              unawaited(model.load());
              return model;
            },
            child: const CountryDetailScreen(),
          ),
        ),
        Routes.tripForm => MaterialPageRoute<Trip>(
          settings: settings,
          builder: (_) =>
              TripFormScreen(args: settings.arguments as TripFormArgs),
        ),
        Routes.settings => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SettingsScreen(),
        ),
        Routes.about => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutScreen(),
        ),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    // select: the whole app rebuilds only when the theme flag changes.
    final dark = context.select((SettingsModel s) => s.dark);
    return MaterialApp(
      title: 'Travel Planner',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn ? const HomeScreen() : const LoginScreen(),
      onGenerateRoute: _route,
    );
  }
}
