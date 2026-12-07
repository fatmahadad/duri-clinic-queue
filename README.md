# دوري · Duri

A clinic queue app built with Flutter: pick a doctor, take a slot, and get a queue number you can watch.

**Portfolio concept demo, not client work.** It was built as a sample of Flutter work: the code is real and the app runs, but there is no client and it is not on any store.

## What it does

- Doctor list with specialty, average visit length, how many people are waiting, and which slot is being seen now
- Doctor screen: today's slots, with taken slots locked and struck through
- Booking a slot returns a queue number, shown in a confirmation dialog
- "حجوزاتي" (my bookings) tab: today's bookings with their queue numbers, and cancel with a confirmation
- Queue numbers are per doctor and climb for each new booking; cancelling frees the slot again
- Everything stored on the device with `shared_preferences`, no account, no network calls
- Arabic-first, right-to-left, Material 3

## How it is built

- Flutter 3.50 / Dart 3.14, Material 3
- No packages beyond `shared_preferences` and `flutter_localizations`
- State is a single `ChangeNotifier` store; the screens are plain widgets, so there is no state-management dependency to learn

```
lib/
  main.dart                  app shell, theme, bottom navigation
  models/clinic.dart         Doctor and Booking models, JSON
  data/queue_store.dart      bookings, queue numbers, slot availability
  screens/                   doctors list, doctor detail, my bookings
test/
  queue_test.dart            queue numbering, slot locking, persistence
  widget_test.dart           booking, cancelling, empty states
```

## Run it

```bash
flutter pub get
flutter test        # 11 tests
flutter run         # Android, iOS, or flutter run -d chrome
```
