# MediTrack: Team of 5, roles and study guide

Each member owns one area of the app, in separate files, so Git conflicts are rare.
Everything below works **offline inside the app**. The Node.js server in `server/` is optional (login + sync).

Shared files (everyone should read them once): `lib/models.dart`, `lib/store.dart`, `lib/main.dart`.

---

## Member 1: Medicines and daily doses
**Files:** `lib/screens/medications_screen.dart`, `lib/screens/dose_history_screen.dart`, the "Needs attention" card in `lib/screens/home_screen.dart`, and the medicine functions in `lib/store.dart` (`toggleTaken`, `refillMedication`, `overdueDoses`, `lowStockMedications`, `dosesTakenOn`).

**Features:** daily dose checklist, stock counter that goes down when a dose is ticked, low-stock warning, refill, dose history for 14 days, "missed dose" alert on the home screen.

**Study:** how a dose is identified (`"medId|HH:mm"` per day), how the pill counter stays in sync with the checklist, how `lowStock` is calculated (less than 3 days of doses left).

**Likely questions:** How does the app know a dose is missed? What happens to the stock when you untick a dose?

**Next step for you:** add local notifications for doses (`flutter_local_notifications`).

---

## Member 2: Appointments and doctors
**Files:** `lib/screens/appointments_screen.dart`, doctor list and `slotsFor()` in `lib/models.dart`, appointment functions in `lib/store.dart`.

**Features:** doctor directory with specialties, time-slot booking based on each doctor's working hours and days off, slots disabled when already past or when you already have an appointment, reschedule/edit, search, filter by specialty, upcoming/past tabs.

**Study:** `slotsFor()` logic, `hasConflict(..., exceptId)`, `StatefulWidget` vs `StatelessWidget`, how one screen is reused for booking and editing (`existing` parameter).

**Likely questions:** How do you prevent double booking? How is rescheduling different from creating a new appointment?

**Next step for you:** load the doctor list from the server instead of the built-in list.

---

## Member 3: Health records
**Files:** `lib/screens/vitals_screen.dart`, `lib/widgets/line_chart.dart`, `Vital` and `VitalType` in `lib/models.dart`.

**Features:** log blood pressure, heart rate, weight and glucose, latest value card, trend chart, history list with delete.

**Study:** the `enum` with an `extension` (labels, units, icons), how `CustomPaint` draws the chart (`_LinePainter`), input validation, why blood pressure has two series.

**Likely questions:** How is the chart drawn without a chart library? Where are the readings stored?

**Next step for you:** add custom date/time when logging a reading, or highlight values outside the reference range.

---

## Member 4: Insights and health report
**Files:** `lib/screens/insights_screen.dart`, `lib/report.dart`, the statistics section of `lib/store.dart` (`adherenceForDay`, `currentStreak`, `bestStreak`, `perMedicineAdherence`).

**Features:** 7-day and 30-day adherence, current and best streak, 30-day chart, adherence per medicine, shareable text report (copy to clipboard).

**Study:** how adherence is calculated (taken doses / expected doses), how streaks are counted, how the report string is assembled with `StringBuffer`.

**Likely questions:** How is the streak calculated? What are the limits of the statistics?
(Answer: they use the current list of medicines for past days, so a newly added medicine lowers past percentages.)

**Next step for you:** export the report as a PDF (`pdf` package).

---

## Member 5: Safety, accessibility, quality, documentation
**Files:** `lib/screens/emergency_screen.dart`, `lib/screens/settings_screen.dart`, `lib/screens/profile_screen.dart`, `lib/main.dart` (theme and text size), `test/widget_test.dart`, `README.md`, `docs/`.

**Features:** emergency Medical ID card, emergency contacts, dark mode, 4 text sizes, 5 theme colors, unit tests, project documentation and presentation.

**Study:** how `MediaQuery` + `TextScaler` change the text size for the whole app, how the theme color is applied (`colorSchemeSeed`), how to write and run tests (`flutter test`), how the GitHub Actions workflow builds the APK.

**Likely questions:** How does the text size setting work? What do your tests cover?

**Next step for you:** Arabic/English language support (`flutter_localizations`).

---

## Optional server (anyone can explain it)
`server/index.js` is a Node.js + Express REST API with accounts and sync. See the README for the API table.
Vitals and emergency contacts are stored only on the phone.

## Demo flow (about 4 minutes)
1. Profile: set name, blood type, allergies. 2. Medicines: add a medicine with a pill count, tick a dose. 3. Visits: book an appointment using a time slot. 4. Health: add two blood pressure readings and show the chart. 5. Insights: show streak and copy the report. 6. Emergency: show the Medical ID. 7. Settings: switch to large text and a new color.
