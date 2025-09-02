# Daily Reminder App (Flutter)

A simple reminder app with dropdowns for **day**, **time**, and **activity**, and a weekly repeating notification (with default sound) when time is up.

## What you get
- `lib/main.dart` – complete UI + scheduling with `flutter_local_notifications` and `timezone`
- `pubspec.yaml` – dependencies declared

> Note: Android/iOS platform folders are **auto-generated** by Flutter and depend on your local SDK versions. To avoid version conflicts, generate them locally as shown below and then run the app.

## Setup

1) Create a project and replace files
```bash
flutter create reminder_app
cd reminder_app
```

2) Get packages
```bash
flutter pub get
```

3) Android manifest changes (required)
Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<manifest ...>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <application
        android:name="io.flutter.app.FlutterApplication"
        android:label="reminder_app"
        android:icon="@mipmap/ic_launcher">
    </application>
</manifest>
```

4) (Optional) Target SDK 34+ already handled by Flutter; ensure Gradle sync is OK.

5) Run
```bash
flutter run
```

## How it works
- Picks **Day of week** (Mon–Sun), **Time** (clock widget), and **Activity** (from provided list).
- Schedules a **weekly** repeating notification using `zonedSchedule` with `DateTimeComponents.dayOfWeekAndTime`.
- On Android 13+, the app requests the **notifications permission** at startup.
- Uses the system **default notification sound/chime**.

## Customizations
- Change the activity list in `activities`.
- To make it **daily** regardless of day, use `DateTimeComponents.time` instead of `dayOfWeekAndTime`.
- Add local persistence (Hive/SharedPreferences) if you want reminders to survive app restarts.