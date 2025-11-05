# RunAlong Setup Checklist

## ✅ Completed Steps

All code has been implemented! The following components are ready:

### Core Code (13 files)
- ✅ Data Models (Race, Runner)
- ✅ Services (LocationService, FirebaseService)
- ✅ Providers (LocationProvider, RaceProvider)
- ✅ Screens (Home, Create Race, Join Race, Dashboard)
- ✅ Widgets (RunnerStatsCard, RaceStatsHeader)
- ✅ Main app with Provider setup
- ✅ Android permissions configured
- ✅ Gradle files configured for Firebase

## 🔧 Required Setup Steps (Before Running)

### Step 1: Firebase Configuration (REQUIRED)

You **must** complete this before the app will work:

1. **Go to Firebase Console**: https://console.firebase.google.com/
2. **Create a new project** (or use existing one)
   - Project name: RunAlong (or any name)
   - Can disable Google Analytics
3. **Add Android app**:
   - Click Android icon
   - Android package name: `com.runalong.run_along`
   - App nickname: RunAlong
   - Click "Register app"
4. **Download google-services.json**:
   - Download the file Firebase gives you
   - Place it here: `android/app/google-services.json`
   ```
   run_along/
   └── android/
       └── app/
           └── google-services.json  ← Must be here!
   ```
5. **Enable Realtime Database**:
   - In Firebase Console → Build → Realtime Database
   - Click "Create Database"
   - Choose your region
   - Start in **test mode** (for development)
   - Note: Test mode expires in 30 days, then you'll need to update rules

### Step 2: Verify Installation

```bash
# 1. Get dependencies
flutter pub get

# 2. Check for any issues
flutter doctor

# 3. Check if android device/emulator is connected
flutter devices
```

### Step 3: Run the App

```bash
flutter run
```

Or press F5 in VS Code / click Run in Android Studio.

## 📱 Testing the App

### Test with Two Devices/Users

**Option 1: Use 2 Physical Devices**
- Build and install on both devices
- One creates a race, shares the Race ID
- Other joins using that ID

**Option 2: Use 1 Device + Android Emulator**
- Run on your phone: `flutter run`
- Run on emulator: Open emulator, then `flutter run`
- Both will appear as separate race participants

**Option 3: Use 2 Emulators**
- Open two Android emulators
- Select device when running: `flutter run -d <device-id>`

### What to Test

1. **Create Race**:
   - Enter name → Create Race
   - Copy the Race ID shown
   - GPS should start tracking (may need to be outdoors)

2. **Join Race** (on second device):
   - Enter name and Race ID
   - Join Race
   - Should see the first user's stats

3. **During Race**:
   - Walk/run around (or simulate in emulator)
   - Distance should increase
   - Stats update every 3 seconds
   - Both users should see each other's stats in real-time

4. **Stop Race**:
   - Click stop button in top-right
   - Confirm stop
   - Returns to home screen

## 🐛 Troubleshooting

### "MissingPluginException" or Firebase errors
- **Problem**: google-services.json not found or Flutter cache issue
- **Fix**:
  ```bash
  flutter clean
  flutter pub get
  flutter run
  ```

### Location permission denied
- **Problem**: Location permissions not granted
- **Fix**: Grant location permissions when app prompts
- Or go to: Settings → Apps → RunAlong → Permissions → Location → Allow

### No GPS signal / Distance not updating
- **Problem**: GPS not working indoors or on emulator
- **Fix**:
  - Test outdoors on a real device
  - For emulator: Use Extended Controls (... button) → Location → Set location manually

### Firebase Database permission denied
- **Problem**: Realtime Database rules are too restrictive
- **Fix**: In Firebase Console → Realtime Database → Rules:
  ```json
  {
    "rules": {
      ".read": true,
      ".write": true
    }
  }
  ```
  Note: This is for testing only! Update rules for production.

### Build fails with Gradle errors
- **Problem**: Gradle sync issues with Firebase plugin
- **Fix**:
  ```bash
  cd android
  ./gradlew clean
  cd ..
  flutter clean
  flutter pub get
  flutter run
  ```

## 📊 Firebase Database Structure

Once you create a race, you can view the data in Firebase Console:

```
Realtime Database → Data

races/
  ABC123/          ← Race ID
    created_at: 1730000000
    is_active: true
    runners/
      runner_abc/
        name: "Alex"
        distance: 1234.5
        pace: 5.2
        elapsed_time: 300
        last_update: 1730000000
```

## 🎯 Next Steps After Testing

Once the prototype works:

1. **Improve UI**: Add more visual polish, animations
2. **Add Maps**: Integrate Google Maps to show routes
3. **Add Auth**: Implement Firebase Authentication
4. **Store History**: Save completed runs to Firestore
5. **Add Features**:
   - Voice feedback
   - Running challenges
   - Social features
   - Profile pictures
   - Run statistics

## 📝 Important Notes

- **Package Name**: The app uses `com.runalong.run_along` - must match Firebase
- **Update Interval**: Stats sync every 3 seconds (configurable in `race_provider.dart`)
- **GPS Accuracy**: Updates every 5 meters (configurable in `location_service.dart`)
- **Battery**: GPS tracking uses battery - inform users
- **Test Mode**: Firebase test mode expires in 30 days

## 🆘 Need Help?

If you encounter issues:

1. Check the README.md for detailed setup instructions
2. Review Firebase Console for any error messages
3. Check Flutter logs: `flutter run --verbose`
4. Verify google-services.json is in the correct location

---

**Ready to run?** Make sure google-services.json is in place, then run `flutter run`!
