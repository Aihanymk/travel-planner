# A planted crash, annotated

**Plant.** In `FakeTripsRepository.getAll` I added one line before the `return`:

```dart
Trip.fromJson({..._trips.first.toJson(), 'budget': 'many'});
```

This is a trip whose `budget` is the string `"many"` instead of a number, as if the server had sent broken data. I ran `flutter run --dart-define=USE_FAKES=true`, signed in and opened My trips. The line was removed afterwards with `git checkout`.

```
E/flutter (16610): [ERROR:flutter/runtime/dart_vm_initializer.cc(40)] Unhandled Exception: budget: expected num, got String (many)
E/flutter (16610): #0      JsonFields.field (package:travel_planner/core/api/json_fields.dart:9:5)
E/flutter (16610): #1      JsonFields.number (package:travel_planner/core/api/json_fields.dart:20:32)
E/flutter (16610): #2      new Trip.fromJson (package:travel_planner/features/trips/trip.dart:25:18)
E/flutter (16610): #3      FakeTripsRepository.getAll (package:travel_planner/features/trips/fake_trips_repository.dart:48:10)
E/flutter (16610): <asynchronous suspension>
E/flutter (16610): #4      TripsModel.load (package:travel_planner/features/trips/trips_model.dart:32:16)
E/flutter (16610): <asynchronous suspension>
```

1. **Message.** `budget: expected num, got String (many)`. It names the field (`budget`), the type it expected (`num`) and what actually came (`String`, value `many`). This is `JsonFieldException.toString()`.
2. **First frame of my own code, with column.** `#0 JsonFields.field (package:travel_planner/core/api/json_fields.dart:9:5)`. Line 9, column 5 is the `throw JsonFieldException(key, '$T', value);` inside `field<T>`, the place where the type check fails. Every frame here is my code, because nothing from Flutter is involved.
3. **Path, read bottom-up.**
   - `TripsModel.load` (trips_model.dart:32) calls `_repo.getAll()`;
   - after an `<asynchronous suspension>` (the `await`), that runs `FakeTripsRepository.getAll` (line 48, the planted line);
   - that calls `Trip.fromJson` (trip.dart:25, `budget: json.number('budget')`);
   - that calls `JsonFields.number` (json_fields.dart:20, `field<num>(key)`);
   - that calls `JsonFields.field`, which throws.

**Why it was "Unhandled".** `TripsModel.load` catches only `ApiException`, and a `JsonFieldException` is not one. The exception therefore escaped the model and reached the zone: the list stayed on the spinner and the console printed the trace.

**Where it is handled on the real path.** `HttpTripsRepository._parse` wraps every `fromJson`. It turns `JsonFieldException` into `BadResponseException('trips.budget: …')`, which *is* an `ApiException`. So with real server data the model catches it and the screen shows "The server sent data the app could not read." with a Retry button instead of hanging, and the log names the field. The fake skipped `_parse` because it never parses JSON, and that is exactly why the plant escaped. The same mapping is tested in `http_countries_repository_test.dart` ("a broken field → BadResponseException naming resource and field").

---

## A real bug the same run found

Before the planted crash, the same run printed a second, unplanned error:

```
══╡ EXCEPTION CAUGHT BY FOUNDATION LIBRARY ╞══
The following assertion was thrown while dispatching notifications for CatalogueModel:
setState() or markNeedsBuild() called during build.
#3      ChangeNotifier.notifyListeners (package:flutter/src/foundation/change_notifier.dart:435:24)
#4      CatalogueModel._notify (package:travel_planner/features/catalogue/catalogue_model.dart:64:21)
#5      CatalogueModel.load (package:travel_planner/features/catalogue/catalogue_model.dart:45:5)
#6      _HomeScreenState.initState (package:travel_planner/features/home/home_screen.dart:29:27)
#7      StatefulElement._firstBuild (package:flutter/src/widgets/framework.dart:5963:55)
```

- **First frame of my own code:** `#4 CatalogueModel._notify … catalogue_model.dart:64:21`, the `notifyListeners()` call.
- **Cause, from #6 and #7:** `HomeScreen.initState` runs during the first build (`_firstBuild`). It called `load()`, and `load()` sets `_loading = true` and notifies *synchronously*, before its first `await`. Provider then tried to mark its scope dirty while Flutter was still building, and Flutter forbids that.
- **Fix:** start the loads in `WidgetsBinding.instance.addPostFrameCallback`, that is, right after the first frame, with a `mounted` check. Commit: "start initial loads after the first frame".
