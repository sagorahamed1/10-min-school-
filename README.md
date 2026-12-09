# Notice 101

A one-screen notice board for students (Flutter). Unread notices stand out, tapping a
notice expands it in place and marks it read at once, and a failed save rolls back with a
Retry snackbar. English and Bangla, light and dark.

## How to run

```bash
flutter pub get
dart run build_runner build -d   # only needed after changing models or providers (generated files are committed)
flutter run
flutter test
```

## Trying the states

The mock API answers `GET /notices` after **5 seconds**, so the skeleton is easy to see.
Saves answer after 600 ms. Tap the bug icon in the app bar for three switches:

| Switch | What you see |
| --- | --- |
| Fail the next load | Error view with Retry (turns itself off after one failure, so Retry works) |
| Fail the next save | Open a notice or tap Mark all read: it flips back to unread and a snackbar offers Retry |
| Return an empty list | Empty state (stands in for "comment out the mock response") |

Turning the internet off does **not** trigger the error state, because the app never leaves the device. Use the switch.

## Structure

```
lib/
  core/        theme (colours + spacing tokens), router, l10n helpers, debug switches
  features/notices/
    domain/        Notice (freezed), NoticesRepository interface + its provider
    data/          Dio mock adapter, DTO, SharedPreferences store, repository impl
    presentation/  controller (Riverpod), screen, widgets
assets/mock/notices.json, assets/translations/{en,bn}.json
```

Presentation never imports `data/`. The repository implementation is injected in `main.dart`
through a provider override.

## Key decisions

- **Dio mock adapter** instead of a fake class, so the repository code is the same as it would be
  against a real server (paths, query, status codes). It keeps read flags in memory.
- **Optimistic updates in one controller.** `markRead` / `markAllRead` change state first, save second,
  and undo only the ids they changed if the save throws. Double taps are blocked with an in-flight id set
  (and a flag for mark-all).
- **Read state survives restart**: after each successful save the repository writes the flag to
  SharedPreferences; at startup the mock server is seeded from it. A failed save never reaches storage.
- **Unread filter keeps the open card visible.** Otherwise the card you just tapped would disappear
  because it became read. It leaves the list when you open something else or switch filter.
- **Unread is not colour only**: tinted card, accent bar, bold title, a "New" pill with a dot, and
  read cards show a double-check icon and faded text. Semantics label says New/Read.
- **Filtering is local** over the full list, so the chips and the unread badge react instantly. The mock
  API still supports `?filter=unread`.
- The brief's sample Bangla text had broken conjuncts after PDF extraction, so I wrote the Bangla strings myself.
  Please have a Bangla speaker review them.
- Freezed is on `4.0.0-dev` because stable freezed 3.x conflicts with the analyzer that `riverpod_generator` 4 needs.

## Bonus done

Category chips, swipe either way to toggle read/unread with Undo (adds a `POST /notices/{id}/unread`
endpoint to the mock), attachment chip when a notice has a `link` (display only, it does not open the URL).

## What I cut

- No widget/golden tests, only controller unit tests (optimistic update, rollback, double tap, mark all).
- Attachment chip doesn't launch the link.
- Theme follows the system; no in-app toggle.
- No real connectivity check.

## With more time

- Widget tests for the three states and the snackbar Retry.
- Real offline detection and a cache for the last list.
- Notice published dates instead of time-of-day only; group by day.
- Animated removal in the Unread filter.

## AI usage log

See [`AI_PROMPTS.md`](AI_PROMPTS.md).
