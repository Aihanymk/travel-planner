import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/trips/fake_trips_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';
import 'package:travel_planner/features/trips/trips_screen.dart';

void main() {
  testWidgets('my trips: offline error and Retry', (tester) async {
    const delay = Duration(milliseconds: 100);
    final model = TripsModel(FakeTripsRepository(fail: true, delay: delay));

    unawaited(model.load());
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: const TripsScreen(),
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
