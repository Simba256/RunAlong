# RunAlong

**Run together virtually with friends** - A real-time GPS-based running app that lets users run together even when they're in different locations.

## Features

- **Create Race**: Host a virtual race and get a shareable Race ID
- **Join Race**: Join an existing race using a Race ID
- **Real-time GPS Tracking**: Track distance, pace, and elapsed time
- **Live Updates**: See other runners' stats in real-time
- **Simple Dashboard**: Clean, minimal UI focused on stats (no maps yet)

## Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase Realtime Database
- **State Management**: Provider
- **GPS Tracking**: Geolocator plugin

## Prerequisites

- Flutter SDK (3.9.2 or higher)
- Android Studio / VS Code with Flutter extensions
- A Firebase account
- An Android device or emulator for testing

## Firebase Setup

### 1. Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or select an existing project
3. Enter project name (e.g., "RunAlong")
4. Follow the setup wizard (you can disable Google Analytics for this prototype)

### 2. Add Android App to Firebase

1. In the Firebase Console, click the Android icon to add an Android app
2. **Android package name**: `com.example.run_along` (or check `android/app/build.gradle` for your actual package name)
3. **App nickname**: RunAlong (optional)
4. **Debug signing certificate SHA-1**: Leave blank for development
5. Click "Register app"

### 3. Download and Add google-services.json

1. Download the `google-services.json` file from Firebase Console
2. Place it in the `android/app/` directory of your Flutter project:
   ```
   run_along/
   └── android/
       └── app/
           └── google-services.json  ← Put it here
   ```

### 4. Enable Firebase Realtime Database

1. In Firebase Console, go to "Build" → "Realtime Database"
2. Click "Create Database"
3. Choose a location (choose one closest to you)
4. Start in **test mode** for development (will allow read/write for 30 days)
   ```json
   {
     "rules": {
       ".read": "now < 1738195200000",
       ".write": "now < 1738195200000"
     }
   }
   ```
5. **IMPORTANT**: Deploy production security rules:
   - See `FIREBASE_SECURITY_SETUP.md` for detailed instructions
   - Security rules file: `database.rules.json`
   - Deploy via Firebase Console or Firebase CLI
   - These rules prevent data manipulation and validate all inputs

### 5. Verify Firebase Configuration

Check that your `android/app/build.gradle` has the Google Services plugin:

```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.3.15'
}

// At the bottom of the file:
apply plugin: 'com.google.gms.google-services'
```

If not present, add it manually.

## Installation

### 1. Clone and Install Dependencies

```bash
cd run_along
flutter pub get
```

### 2. Run the App

```bash
flutter run
```

Or use your IDE's run button.

## Project Structure

```
run_along/
├── lib/
│   ├── main.dart                      # App entry & Firebase init
│   ├── models/
│   │   ├── race.dart                  # Race data model
│   │   └── runner.dart                # Runner data model
│   ├── providers/
│   │   ├── location_provider.dart     # GPS state management
│   │   └── race_provider.dart         # Race state management
│   ├── services/
│   │   ├── firebase_service.dart      # Firebase operations
│   │   └── location_service.dart      # GPS tracking
│   ├── screens/
│   │   ├── home_screen.dart           # Create/Join race options
│   │   ├── create_race_screen.dart    # Host new race
│   │   ├── join_race_screen.dart      # Join existing race
│   │   └── race_dashboard_screen.dart # Live race stats
│   └── widgets/
│       ├── runner_stats_card.dart     # Runner stats display
│       └── race_stats_header.dart     # User stats header
├── android/                            # Android configuration
└── pubspec.yaml                        # Dependencies
```

## How It Works

### 1. Creating a Race

- User enters their name
- App requests location permissions
- Generates a random 6-character Race ID
- Creates a race node in Firebase Realtime Database
- Starts GPS tracking and displays the dashboard

### 2. Joining a Race

- User enters their name and a Race ID
- App verifies the race exists and is active
- Adds user as a runner to the race
- Starts GPS tracking and displays the dashboard

### 3. During a Race

- GPS tracks user's position every 5 meters
- Distance is calculated using the Haversine formula
- Pace is calculated as a rolling average over recent speeds
- Stats are synced to Firebase every 3 seconds
- Real-time updates show other runners' stats
- Users can stop/leave the race at any time

### Data Structure in Firebase

```
races/
  {race_id}/
    created_at: 1234567890
    is_active: true
    runners/
      {runner_id_1}/
        name: "Alex"
        distance: 1234.5
        pace: 5.2
        elapsed_time: 300
        last_update: 1234567890
        latitude: 37.7749
        longitude: -122.4194
      {runner_id_2}/
        ...
```

## Permissions

The app requires the following Android permissions:

- `ACCESS_FINE_LOCATION` - For precise GPS tracking
- `ACCESS_COARSE_LOCATION` - For approximate location
- `ACCESS_BACKGROUND_LOCATION` - For tracking while app is in background
- `INTERNET` - For Firebase communication

These are already configured in `android/app/src/main/AndroidManifest.xml`.

## Troubleshooting

### Firebase Not Initialized Error

- Ensure `google-services.json` is in `android/app/`
- Run `flutter clean` and `flutter pub get`
- Rebuild the app

### Location Permission Denied

- Grant location permissions when prompted
- On Android, go to Settings → Apps → RunAlong → Permissions → Location → Allow

### No GPS Signal

- Test on a real device outdoors for best results
- Emulator GPS can be configured in Android Studio

### Firebase Rules Denied

- Check that Realtime Database rules allow read/write
- Verify rules in Firebase Console → Realtime Database → Rules

## Future Enhancements

The code is structured to easily support these features:

- Google Maps integration for route visualization
- Friend markers on the map based on distance
- User authentication (Firebase Auth)
- Persistent run history (Firestore)
- Voice feedback for stats
- Running challenges and leaderboards
- Social features (photos, comments)

## Development Notes

- **Update Frequency**: Stats sync every 3 seconds (configurable in `race_provider.dart`)
- **Distance Filter**: GPS updates every 5 meters (configurable in `location_service.dart`)
- **Pace Calculation**: Rolling average of last 10 speed samples
- **Race IDs**: 6-character alphanumeric (excludes confusing characters like 0, O, I, 1)

## Dependencies

All dependencies are defined in `pubspec.yaml`:

```yaml
dependencies:
  firebase_core: ^3.8.1
  firebase_database: ^11.3.3
  geolocator: ^13.0.2
  permission_handler: ^11.3.1
  provider: ^6.1.2
  uuid: ^4.5.1
```

## License

This project is a prototype for educational purposes.

## Contact

For questions or feedback, please open an issue in the repository.

---

**Happy Running!**
