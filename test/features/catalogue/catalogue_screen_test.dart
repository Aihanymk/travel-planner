import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/catalogue/catalogue_model.dart';
import 'package:travel_planner/features/catalogue/catalogue_screen.dart';
import 'package:travel_planner/features/catalogue/fake_countries_repository.dart';

void main() {
  testWidgets('catalogue: offline error and Retry', (tester) async {
    // A delay, so the loading state is visible between the tap and the answer.
    const delay = Duration(milliseconds: 100);
    final model = CatalogueModel(
      FakeCountriesRepository(fail: true, delay: delay),
    );

    unawaited(model.load());
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: const CatalogueScreen(),
        ),
      ),
    );
    await tester.pump(delay);

    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(delay);
    expect(find.text('No connection'), findsOneWidget);
  });
}
