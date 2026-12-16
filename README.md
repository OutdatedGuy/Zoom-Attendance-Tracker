# Attendance Tracker for Zoom

A Flutter app for identifying people who joined a Zoom meeting after its scheduled start. Import a Zoom participant report, choose the meeting's start date and time, and quickly see who arrived late.

## How to use

1. Download the meeting's participant report as a CSV from Zoom's **Usage Reports**.
2. Open Attendance Tracker for Zoom and import the CSV using the file picker or drag and drop.
3. Set the meeting start date and time.
4. Review the late attendees, and copy their names if needed.

The app supports the standard participant report CSV from Zoom. It does not require a Zoom sign-in or an app account.

## Run from source

Install Flutter 3.50.x, clone this repository, and run these commands from its root:

```sh
flutter pub get
flutter run
```

`flutter run` starts the app on a connected device or an available Flutter target. For other development and build options, see the [Flutter documentation](https://docs.flutter.dev/).

## Privacy

Participant reports are processed locally on your device. The app does not send or permanently store imported data; it remains in temporary memory while the app is open and is cleared when you close it. The app works offline.

For help, visit the [support page](web/support.html). See the [privacy policy](web/privacy.html) for more details.
