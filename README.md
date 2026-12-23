# VIVA: a fitness app with a chatbot, in Flutter and Firebase

A two-sided fitness app. Clients plan their activities, get reminders, keep a weekly score, calculate their BMR and talk to a fitness chatbot. Trainers get their own home screen. Firebase handles accounts and data.

## What is in it

- Sign-up and sign-in with Firebase Auth, email and password. The profile and the user type live in Firestore `USERS`, and the session is kept with `shared_preferences` so the app does not ask again on restart.
- Activity planner. Each day's activities are written to `USERS/{user}/Activities/{yyyy-MM-dd}/{date} Activities` with the activity name, the time, who it is with and a done flag.
- Reminders. An activity can carry an alarm sound from `assets/alarms/`, scheduled with `flutter_local_notifications` as a timezone-aware `TZDateTime`, with `alarm` initialized at startup for the alarm itself.
- Weekly score. The week starts on Saturday. The screen reads the week's activities, counts done, on-time and missed ones, and shows the percentage with `percent_indicator`.
- Calendar. Scheduled activities in a month view with `table_calendar`.
- BMR calculator. Mifflin-St Jeor, with the male and female formulas, on its own screen with a result page.
- Chatbot. A chat screen that sends messages to a GetCody.ai bot and keeps the conversation id. Voice input through `speech_to_text` with a mic and stop toggle. Typing "activity" or "calendar" opens that screen directly instead of asking the bot.
- Trainer side. A trainer home screen and a trainer list read from Firestore.

## Stack

Flutter and Dart (SDK 3.4+), Firebase Core, Auth, Firestore and Storage, `speech_to_text`, `table_calendar`, `alarm` with `flutter_local_notifications` and `timezone`, `percent_indicator`, `image_picker`, `cached_network_image`.

## Running it

```bash
flutter pub get
flutter run
```

The app needs a Firebase project. `lib/firebase_options.dart` and `android/app/google-services.json` point at the project it was built with, so replace both with your own (`flutterfire configure`) before running.

The chat screen needs a GetCody API key. It is read at build time, so it never sits in the repository:

```bash
cp env.example.json env.json     # then put your key in env.json
flutter run --dart-define-from-file=env.json
```

`env.json` is gitignored. Without it the rest of the app runs normally and the chat screen says the key is missing instead of calling the API.

## What was interesting

- **Modelling activities by user and by day.** Each day is its own subcollection, so opening a day is one small read and building a week's score is a short fan-out, instead of downloading every activity and filtering in the client.
- **Reminders are the fiddly part.** Local notifications on Android need a permission, a channel and a timezone, and a time in the past has to be skipped rather than scheduled. The notification handler initializes the timezone database and schedules from the device clock.
- **One login, two apps.** Clients and trainers share the same sign-in, and the stored user type decides which home screen the navigation helper opens.
- **Voice in the chat.** Speech recognition is driven from the mic button with a listening flag, so the icon matches the state of the microphone and the recognised text lands in the input field before sending.

## Notes

- Week starts on Saturday.
- No automated tests yet.
