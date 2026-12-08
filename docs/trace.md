# A planted crash, annotated

Plant: in `FakeTripsRepository`, change the `budget: 2500` of the first trip into a string by building it through `Trip.fromJson({... 'budget': '2500' ...})`, run with `USE_FAKES=true`, open My trips.
(Or any other crash you planted — what matters is the annotation.)

```
<paste the trace from the Run tab>
```

1. **Message:** <…>
2. **First own frame, with column:** `#0 … (package:travel_planner/…/…dart:LINE:COLUMN)` — <what is at that column>
3. **Path:** <frame ← frame ← <asynchronous suspension> ← …>

**Where it is handled:** <the repository maps JsonFieldException to BadResponseException, so the screen shows "Unexpected data" instead of crashing — when the data comes through HttpTripsRepository>.
