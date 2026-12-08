import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/auth/http_auth_repository.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/countries_repository.dart';
import 'features/catalogue/fake_countries_repository.dart';
import 'features/catalogue/file_countries_cache.dart';
import 'features/catalogue/http_countries_repository.dart';
import 'features/settings/settings_model.dart';
import 'features/trips/fake_trips_repository.dart';
import 'features/trips/http_trips_repository.dart';
import 'features/trips/trips_model.dart';
import 'features/trips/trips_repository.dart';

/// Composition root: the only file that names Http… and Fake… classes.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final settings = SettingsModel(
    prefs,
    dark: await prefs.getBool(SettingsModel.darkKey) ?? false,
    defaultRegion: await prefs.getString(SettingsModel.regionKey),
    avatarPath: await prefs.getString(SettingsModel.avatarKey),
  );

  final store = SecureStore();
  final token = await store.readToken();

  final AuthRepository auth;
  final CountriesRepository countries;
  final TripsRepository trips;
  if (Env.useFakes) {
    auth = FakeAuthRepository();
    countries = FakeCountriesRepository();
    trips = FakeTripsRepository();
  } else {
    final client = ApiClient.defaultHttpClient();
    auth = HttpAuthRepository(
      ApiClient(client, host: Env.authHost, store: store, sendToken: false),
    );
    countries = HttpCountriesRepository(
      // REST Countries has its own key, so our user token is not sent there.
      ApiClient(
        client,
        host: Env.countriesHost,
        store: store,
        defaultQuery: {'api-key': Env.countriesKey},
        sendToken: false,
      ),
      FileCountriesCache(),
    );
    trips = HttpTripsRepository(
      ApiClient(client, host: Env.tripsHost, store: store),
      basePath: Env.tripsPath,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<CountriesRepository>.value(value: countries),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => AuthModel(auth, store, token: token),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              CatalogueModel(countries, region: settings.defaultRegion),
        ),
        ChangeNotifierProvider(create: (_) => TripsModel(trips)),
      ],
      child: App(signedIn: token != null),
    ),
  );
}
