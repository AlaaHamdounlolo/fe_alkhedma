# FL-REV-01 Verification Evidence

**WBS / task:** FL-REV-01 — Review submission and Provider reply UI
**Human Owner:** Aya
**Evidence date:** 19 December 2026 (Africa/Cairo)
**Status:** Implemented — Not Verified (live Backend integration and human acceptance remain outside this run)

## Scope implemented

- Customer Review form with a Completed Booking guard.
- 1–5 star selection and optional Arabic comment capped at 1,000 characters.
- Provider single-reply form capped at 1,000 characters.
- Published Review/reply state is read-only; edit/delete controls are not exposed.
- Stable `Idempotency-Key` reuse across an explicit retry after an uncertain/failed mutation.
- Typed API repository for the approved Reviews routes:
  - `GET /api/v1/providers/{providerId}/reviews`
  - `POST /api/v1/bookings/{bookingId}/review`
  - `POST /api/v1/reviews/{reviewId}/reply`
- DI registration and named GoRouter routes for the two forms.
- No review attachments, direct Firestore writes, rating-summary calculation, or unapproved moderation/edit flow.

## Files changed

- `lib/features/reviews/domain/review_models.dart`
- `lib/features/reviews/domain/review_repository.dart`
- `lib/features/reviews/data/api_review_repository.dart`
- `lib/features/reviews/application/review_cubit.dart`
- `lib/features/reviews/presentation/review_screens.dart`
- `lib/core/di/injection_container.dart`
- `lib/core/router/app_router.dart`
- `test/features/reviews/review_cubit_test.dart`
- `test/features/reviews/review_repository_test.dart`
- `test/features/reviews/review_screen_test.dart`

## Checks run

Environment: Windows, Flutter SDK from `C:\Users\EL-Hamd\flutter`, Android/Flutter widget test binding.

| Check | Command | Result |
|---|---|---|
| Reviews-focused tests | `flutter test test/features/reviews` | **14 passed** |
| Reviews-focused analyzer | `flutter analyze lib/features/reviews lib/core/di/injection_container.dart test/features/reviews` | **No errors**; 6 existing/info-level issues (initializing-formal suggestions and Flutter Material deprecation) |
| Dart formatting | `dart format lib/features/reviews lib/core/di/injection_container.dart lib/core/router/app_router.dart test/features/reviews` | Completed; 10 files checked, 6 reformatted |
| Whitespace/diff hygiene | `git diff --check` | Clean |
| Full Flutter suite | `flutter test` | **117 total; 116 passed, 1 failed** |

## Acceptance coverage

| Requirement | Evidence |
|---|---|
| Customer can review only after Completed | Cubit and Widget tests reject `Accepted` and render the form for `Completed` |
| Rating 1–5 and optional comment ≤1,000 | Cubit validation and repository contract tests |
| One review / duplicate response | Conflict mapping test for `409 DUPLICATE_REVIEW`; Backend remains authoritative |
| Published Review immutable | Cubit and Widget tests verify fields and submit are locked after publication |
| Provider one-time reply | Provider Cubit tests cover validation, publish and existing-reply immutable state |
| Approved API/auth/idempotency path | Repository tests verify routes, Bearer token and `Idempotency-Key` headers |
| Arabic RTL/accessibility basics | Arabic labels, Directionality, semantic star labels and shared Design System widgets |

## Not verified / limitations

- `BE-REV-01` is implemented on its dedicated branch but is not merged into the current `canonical/main` checkout. Live API authorization, Completed-state enforcement, transaction atomicity, RatingSummary updates and real duplicate handling require `BE-REV-01` plus `INT-REV-01` integration evidence.
- Booking History/Provider Details production callers are not added here; their cross-feature wiring belongs to `INT-REV-01` and the completed Booking flow. The form routes expose typed arguments and dismissal behavior for that integration.
- Android/device and live Firebase verification were not required for this UI task and were not run.
- The full-suite failure is pre-existing and outside FL-REV-01: `test/features/booking/booking_request_screen_test.dart:30` expected `إرسال طلب الحجز`, but the current Booking screen rendered no matching button. No Reviews test failed.
- `flutter analyze` for the whole repository still reports unrelated existing Booking/`dio` errors in `lib/features/booking/data/booking_remote_data_source.dart`; the scoped Reviews analyzer has no errors.

This record is technical evidence only. It does not mark the WBS task accepted or replace the required human review/merge and live integration evidence.
