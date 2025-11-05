# RunAlong Testing Guide

This guide will help you test all the improvements made to the RunAlong app.

## Prerequisites

1. **Flutter SDK installed** (3.9.2 or higher)
2. **Android device or emulator** with GPS capabilities
3. **Firebase project configured** (see README.md)
4. **Firebase security rules deployed** (see FIREBASE_SECURITY_SETUP.md)

## Setup Instructions

### 1. Get the Latest Code

```bash
# If you haven't cloned yet
git clone https://github.com/Simba256/RunAlong.git
cd RunAlong

# Switch to the improvement branch
git checkout claude/project-review-analysis-011CUq9Qq6RiEj2p8Nygg61z

# Or pull latest changes if already on the branch
git pull origin claude/project-review-analysis-011CUq9Qq6RiEj2p8Nygg61z
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Verify No Build Errors

```bash
# Check for any syntax or analysis errors
flutter analyze

# Expected output: "No issues found!"
```

### 4. Deploy Firebase Security Rules

**Important**: Deploy the security rules before testing!

**Option A: Firebase Console**
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project (`runalong-a0ec3`)
3. Go to Realtime Database → Rules
4. Copy contents of `database.rules.json`
5. Paste and click "Publish"

**Option B: Firebase CLI**
```bash
# Install Firebase CLI if needed
npm install -g firebase-tools

# Login and deploy
firebase login
firebase deploy --only database
```

### 5. Connect Your Device

**For Android Device:**
- Enable Developer Options
- Enable USB Debugging
- Connect via USB
- Run: `flutter devices` to verify connection

**For Android Emulator:**
- Open Android Studio
- Start an AVR emulator with Google Play Services
- Run: `flutter devices` to verify

## Running the App

### Start the App

```bash
# Run in debug mode
flutter run

# Or run in release mode (better performance)
flutter run --release
```

### Hot Reload During Development

While the app is running:
- Press `r` to hot reload (quick refresh)
- Press `R` to hot restart (full restart)
- Press `q` to quit

## Testing Checklist

### ✅ Test 1: Input Validation

**Create Race Screen:**
- [ ] Try creating race with empty name → Should show error "Name cannot be empty"
- [ ] Try name with only spaces → Should show error
- [ ] Try name with 51+ characters → Should show error "Name must be at most 50 characters"
- [ ] Try name with special characters (e.g., "Test@#$") → Should show error about valid characters
- [ ] Create with valid name (e.g., "Alice") → Should succeed

**Join Race Screen:**
- [ ] Try joining with empty name → Should show error
- [ ] Try with empty race ID → Should show error "Race ID cannot be empty"
- [ ] Try with wrong length race ID (e.g., "ABC") → Should show error "Race ID must be exactly 6 characters"
- [ ] Try with invalid characters (e.g., "ABC01I") → Should show error (I not in valid chars)
- [ ] Join with valid credentials → Should succeed

### ✅ Test 2: Race Creation Flow

1. **Create a Race:**
   - [ ] Open app → Home screen shows "Create Race" and "Join Race" buttons
   - [ ] Tap "Create Race"
   - [ ] Enter your name (e.g., "Runner1")
   - [ ] Tap "Create Race" button
   - [ ] Should prompt for location permission → Grant permission
   - [ ] Dialog appears showing 6-character Race ID
   - [ ] Copy the Race ID (you'll need it for Test 3)
   - [ ] Tap "Continue to Waiting Room"
   - [ ] Waiting Room screen appears showing:
     - Your race ID at the top
     - "Runners (1)" section with your name
     - Badge showing "Creator" and "You"
     - "Start Race" button (disabled - need 2+ runners)

### ✅ Test 3: Race Joining Flow (Use 2nd Device or Emulator)

1. **Join from Second Device:**
   - [ ] Open app on second device/emulator
   - [ ] Tap "Join Race"
   - [ ] Enter a different name (e.g., "Runner2")
   - [ ] Enter the Race ID from Test 2
   - [ ] Tap "Join Race" button
   - [ ] Grant location permission
   - [ ] Should navigate to Waiting Room
   - [ ] Both runners appear in the list

2. **Verify on First Device:**
   - [ ] First device automatically shows 2 runners now
   - [ ] "Start Race" button is now enabled (green/orange)

### ✅ Test 4: Race Start & GPS Tracking

1. **Start the Race (from creator device):**
   - [ ] Tap "Start Race" button
   - [ ] Countdown appears: 3... 2... 1...
   - [ ] Race Dashboard appears showing:
     - Map with your current location (blue dot)
     - Personal stats: Distance (0.00 km), Pace (--:--), Time (00:00)
     - Live leaderboard with both runners
     - "Stop Race" button at bottom

2. **Test GPS Tracking:**
   - [ ] Start walking/moving with your device
   - [ ] Distance should start increasing (e.g., 0.01, 0.02, 0.03 km)
   - [ ] Pace should appear after a few seconds (e.g., 5:30 min/km)
   - [ ] Time keeps counting up
   - [ ] Orange line appears on map showing your route
   - [ ] Both devices show updated stats in real-time (1-3 second updates)

### ✅ Test 5: Live Leaderboard

- [ ] Verify runner with more distance appears higher in leaderboard
- [ ] Top 3 runners show colored badges (🥇 gold, 🥈 silver, 🥉 bronze)
- [ ] Each runner card shows:
  - Name
  - "Live" or "Idle" indicator (green for live, gray for idle)
  - Distance in km
  - Pace in min/km
- [ ] "Live" indicator shows "Just now" when actively updating
- [ ] If a runner stops moving, indicator changes to "Xs ago"

### ✅ Test 6: Error Handling & Network Resilience

**Network Issues:**
- [ ] Turn on Airplane Mode during race
- [ ] Stats should continue tracking locally
- [ ] Turn off Airplane Mode
- [ ] Stats should sync automatically
- [ ] Check debug logs for retry messages

**GPS Issues:**
- [ ] Go indoors (weak GPS signal)
- [ ] App should handle gracefully (no crashes)
- [ ] GPS accuracy may decrease but pace should remain stable (no wild swings)

### ✅ Test 7: Race Completion

1. **Stop the Race:**
   - [ ] Tap "Stop Race" button
   - [ ] Confirmation dialog appears
   - [ ] Tap "Stop Race" to confirm
   - [ ] Race Summary screen appears showing:
     - Trophy icon
     - "Race completed!" message
     - Final leaderboard with all runners ranked
     - Each runner's final distance and pace
     - Race duration
   - [ ] Tap "Back to Home"
   - [ ] Returns to home screen

2. **Verify on Other Device:**
   - [ ] Second device also shows Race Summary
   - [ ] Same final results

### ✅ Test 8: Memory & Performance

**Long Run Test:**
- [ ] Let the app run for 10+ minutes while moving
- [ ] Check device memory usage (Settings → Developer Options → Memory)
- [ ] Memory should stay stable (route points limited to 1000)
- [ ] App should remain responsive
- [ ] No crashes or slowdowns

### ✅ Test 9: Multiple Races

1. **Create and Complete First Race**
2. **Return to Home**
3. **Create a New Race:**
   - [ ] New race ID generated
   - [ ] Can successfully create and join
   - [ ] Previous race data doesn't interfere

### ✅ Test 10: Edge Cases

**Invalid Race ID (Join Screen):**
- [ ] Try joining non-existent race ID → Should show "Race not found"

**Leaving Waiting Room:**
- [ ] Join a race, then press back button
- [ ] Should return to home screen
- [ ] Race should still exist for other participants

**Permission Denial:**
- [ ] Try creating race without granting location permission
- [ ] Should show error with "Open Settings" button
- [ ] Tapping "Open Settings" opens app settings

**Rapid Tapping:**
- [ ] Rapidly tap "Create Race" button multiple times
- [ ] Should only create one race (loading state prevents duplicates)

## Performance Benchmarks

Expected performance on mid-range Android device:

- **GPS Update Frequency:** 1-3 seconds
- **Firebase Sync Delay:** < 1 second (with good internet)
- **UI Frame Rate:** 60 FPS (check with `flutter run --profile`)
- **Memory Usage:** 80-150 MB (stable over time)
- **Battery Drain:** Similar to Google Maps during navigation

## Debug Logging

To see detailed logs during testing:

```bash
# Filter Flutter logs
flutter logs | grep -E "(RunAlong|Firebase|Location|GPS)"

# Or view all logs
flutter logs
```

**Look for:**
- ✅ "Firebase initialized successfully"
- ✅ "Location permissions granted"
- ✅ "Race created: [RACE_ID]"
- ✅ "Runner joined: [NAME]"
- ⚠️ Any retry messages (network issues)
- ❌ Any error messages

## Common Issues & Solutions

### Issue: "Firebase not initialized"
**Solution:** Make sure `google-services.json` is in `android/app/`

### Issue: "Location permission denied"
**Solution:**
- Check AndroidManifest.xml has location permissions
- Grant permission in device settings
- Restart app

### Issue: GPS not working in emulator
**Solution:**
- In Android Studio, go to Extended Controls (⋮)
- Location → Set custom location or use location playback

### Issue: "Failed to update runner stats"
**Solution:**
- Check Firebase security rules are deployed
- Verify internet connection
- Check Firebase console for errors

### Issue: Stats not syncing between devices
**Solution:**
- Verify both devices have internet
- Check Firebase Realtime Database console shows data
- Look for retry messages in logs

### Issue: App crashes on start
**Solution:**
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

## What's New in This Version

These improvements are new and should be tested:

1. **Input Validation** - All forms now validate inputs properly
2. **Error Retry Logic** - Network errors automatically retry with exponential backoff
3. **GPS Accuracy** - Outlier detection filters GPS glitches
4. **Memory Management** - Route points limited to prevent memory leaks
5. **Firebase Security** - Rules prevent data manipulation

## Success Criteria

The app passes testing if:
- ✅ All validation works correctly
- ✅ Races can be created and joined
- ✅ GPS tracking works accurately
- ✅ Real-time sync between devices works
- ✅ No crashes during normal operation
- ✅ Memory usage remains stable
- ✅ Handles network issues gracefully

## Reporting Issues

If you find bugs:

1. Note the exact steps to reproduce
2. Check logs: `flutter logs > app_logs.txt`
3. Note device details (model, Android version)
4. Take screenshots if applicable

---

## Quick Start (TL;DR)

```bash
# Get code
git checkout claude/project-review-analysis-011CUq9Qq6RiEj2p8Nygg61z
flutter pub get

# Deploy security rules (Firebase Console or CLI)
firebase deploy --only database

# Run
flutter run

# Test
1. Create race with valid name
2. Join from another device with Race ID
3. Start race and walk around
4. Verify GPS tracking and real-time updates
5. Stop race and view results
```

Happy testing! 🏃‍♂️🏃‍♀️
