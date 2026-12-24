# GrowRight — Child-growth screening

A free, offline, non-diagnostic child-growth screening app for parents and
caregivers, built for **Food for Thought / Zero Stunting Foundation**
(Kampala, Uganda), implementing the concept note *"Proposed Free Mobile
Application for Child Growth Screening Using the WHO Child Growth
Standards."*

> A free child-growth screening tool that helps parents and caregivers
> interpret a child's height-for-age measurement using the WHO Child Growth
> Standards.

## What it does

A parent or caregiver enters only what the calculation needs:
- the child's sex,
- date of birth and date of measurement,
- length or height (cm), and
- whether the child was measured lying down or standing,

and GrowRight shows:
- the height-for-age **Z-score** (2 decimals),
- the **WHO categorization**: Normal / Stunted / Severely stunted,
- the explanation and disclaimer wording from the concept note,
- the WHO reference values (median, −2 SD, −3 SD) at the child's age,
- the child's point on the WHO growth chart for their sex, and
- a "How this was calculated" panel (age in days, M, S, formula), so the
  calculation is transparent.

Tabs: **Check** (form → result), **Charts** (separate WHO charts and tables
for boys and girls, 0–2 / 2–5 / 0–5 years, tap to read values), **Learn**
(how to measure, what Z-scores and stunting mean, when to see a health
worker), **About** (organisations, limitations, privacy, contact).

## Privacy (concept note §6)

The growth check (Check, Charts, Learn) is unchanged:

- No account, no registration, no names, photos, phone, email or location.
- Nothing is stored: no database, no SharedPreferences, no files. Form data
  lives in memory only and disappears when the app closes.
- It works fully offline and never uses the network.
- The disclaimer is shown on launch, on the form and on every result.

The **Surveys** tab (below) is separate and opt-in. It is only for mothers
enrolled in the Zero Stunting programme and their guides, needs a sign-in
and an internet connection, and sends answers to the Food for Thought
platform. It also stores nothing on the phone: the sign-in token is kept in
memory and forgotten when the app closes. Because of this tab the app now
requests the INTERNET permission.

## Surveys tab (online only)

The Surveys tab connects to the platform's JSON API (the `api/` folder of
the PHP site one level up) and stores everything in the same database as
the web platform.

| Who | Signs in with | Can do |
|---|---|---|
| Mother (participant) | Her name only (if several enrolled mothers share it, she picks hers by village and the last 3 phone digits) | Answer her twice-monthly check-in questions (the IVR question bank for her module) |
| Guide (data collector) | Platform username + password | Find a mother; record the **baseline enrolment questionnaire** (Module A or Module B & C); add a **new mother who is not registered yet** straight from the baseline form (saving registers her and gives her a participant ID); ask the check-in questions with her; read both baseline questionnaires |

How it behaves:

- **No internet, no entry.** Every online screen is opened through
  `openWhenOnline()` (`lib/online/online_gate.dart`), which first pings the
  server. If it can't be reached the screen does not open; the person sees
  "You need internet for this" with *Try again*.
- **Questions come from the server**, so the app always shows the current
  questionnaire without an update.
- **Answers are only in memory until Submit.** If the connection drops
  while sending, the answers stay on screen; pressing Submit again is safe
  because every submission carries an id the server de-duplicates.
- Saved data is identical to the web platform: baseline surveys go to
  `baseline_surveys` / `baseline_answers` (a baseline length becomes the
  child's first growth record); check-ins go to `call_sessions` /
  `survey_answers` with call type `app_self_report` or `app_guided`, and
  raise the same alerts and schedule the next call the same way as an IVR
  call.

Code: `lib/online/` (API client, session, models, question widgets) and
`lib/screens/online/`. Tests: `test/online_test.dart`.

### Pointing the app at the server

All API settings live in `lib/api_config.dart`: the server address, every
endpoint name (`ApiConfig.ping`, `guideLogin`, `participantLogin`,
`logout`, `mothers`, `baseline`, `monitoring`) and the timeouts. Screens
never write endpoint names themselves, so a renamed or moved endpoint is
changed in that one file.

Set the API address when running or building:

```bash
# Android emulator talking to XAMPP on the same computer (the default):
flutter run --dart-define=API_BASE_URL=http://10.0.2.2/ffts_ivr/api

# A real phone on the same Wi-Fi (use the computer's IPv4 from ipconfig):
flutter run --dart-define=API_BASE_URL=http://192.168.1.20/ffts_ivr/api
flutter build apk --release --dart-define=API_BASE_URL=https://your-server/ffts_ivr/api
```

`android:usesCleartextTraffic="true"` is set so plain `http://` works for
local XAMPP testing. For a real deployment serve the API over HTTPS and
remove that attribute from `android/app/src/main/AndroidManifest.xml`.

The older registration screen (`registration_screen.dart`,
`measurement_screen.dart`) is not reachable from the app and is unused.

## How the calculation works

`lib/logic/growth_calculator.dart`:

- Age = whole days between the two calendar dates (UTC, so DST can't shift
  it); months = days ÷ 30.4375 (WHO convention).
- < 731 days → WHO *length-for-age* (recumbent); ≥ 731 days → WHO
  *height-for-age* (standing). Up to 1856 days (60 months).
- WHO fixes L = 1 for this indicator, so `Z = (X − M) / (M × S)`, with M and
  S linearly interpolated between whole months (`lib/data/who_lms_data.dart`).
- If the child was measured in the non-standard position, the WHO 0.7 cm
  correction is applied (standing < 2 y: +0.7; lying ≥ 2 y: −0.7).
- Z is rounded to 2 decimals and classified: < −3 severely stunted, < −2
  stunted, otherwise normal. |Z| > 6 is rejected as implausible (WHO flag
  limits) and the user is asked to re-measure. Z > +3 shows an extra note.

`test/growth_calculator_test.dart` checks the reference data against every
row of the WHO *Simplified field tables* (length-for-age, boys and girls,
0–2 years) included in the parent folder.

## Project structure

```
lib/
  main.dart                     App entry point (portrait)
  theme/app_theme.dart          Colors, typography, Material 3 theme
  data/who_lms_data.dart        WHO M/S reference tables (L = 1)
  logic/growth_calculator.dart  Age, posture correction, Z-score, category
  models/screening_result.dart  Enums, result, exceptions, age formatting
  screens/
    welcome_screen.dart         Purpose + limitations, shown on each launch
    home_shell.dart             Bottom navigation (Check/Charts/Learn/About)
    check_screen.dart           Guided 4-step form
    result_screen.dart          Z-score, category, gauge, chart, calculation
    charts_screen.dart          WHO charts & tables for boys and girls
    learn_screen.dart           Measuring guide and education
    about_screen.dart           Organisations, limitations, privacy, contact
  widgets/
    growth_chart.dart           Custom-painted WHO chart with touch readout
    zscore_gauge.dart           −4..+4 SD gauge
    disclaimer_card.dart        Limitation banner
    common.dart                 Shared tiles, labels, banners
```

## Running

```bash
flutter pub get
flutter test
flutter run                 # on a connected Android phone / emulator
flutter build apk --release # build/app/outputs/flutter-apk/app-release.apk
```

## Before release (concept note §9)

1. Validate Z-scores against WHO Anthro across many ages and measurements.
   For the highest precision, replace the monthly tables with WHO's
   day-by-day LMS tables (monthly interpolation differs only slightly).
2. Usability testing with parents and caregivers, including users with low
   literacy; consider Luganda and other local language translations.
3. Privacy, regulatory and WHO-attribution review.
4. Create a release signing key (`android/app/build.gradle.kts` still uses
   debug signing), set a final application ID, and prepare store assets.
