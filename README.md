# MediTrack

A Flutter mobile app to book medical appointments and track daily medicine doses.
College course project.

## Features
- **Appointments**: choose a doctor, date and time, add notes, mark as done or delete, upcoming/past tabs, double-booking check
- **Medicines**: add medicines with dosage and one or more daily times, tick doses as taken each day
- **Home dashboard**: today's dose progress, next appointment, 7-day adherence chart, daily health tip
- **Profile**: name, blood type, allergies, dark mode, clear data
- All data is stored locally on the phone (`shared_preferences`), no internet needed

## Run locally
Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable).

```bash
flutter create . --platforms=android --project-name meditrack --org com.college
flutter pub get
flutter run                 # on a connected phone or emulator
flutter build apk --release # APK at build/app/outputs/flutter-apk/app-release.apk
```

## Get the APK from GitHub (no Flutter install needed)
1. Push this folder to a GitHub repository (branch `main`).
2. Open the **Actions** tab, then the **Build APK** run, and download the `MediTrack-apk` artifact.
3. To publish a release: `git tag v1.0.0 && git push origin v1.0.0`. The APK is attached to the release automatically.

## Project structure
```
lib/
  main.dart                  app entry + bottom navigation
  models.dart                Appointment, Medication, Profile, sample doctors
  store.dart                 state + local storage
  screens/                   home, appointments, medications, profile
.github/workflows/build-apk.yml   builds the APK in the cloud
```

## Ideas for future work
Local notification reminders, backend/login, real doctor directory, export history as PDF.
