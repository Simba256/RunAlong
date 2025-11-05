# Firebase Security Rules Setup

## Overview

This document explains the Firebase Realtime Database security rules for RunAlong and how to deploy them.

## Security Rules Summary

The `database.rules.json` file contains security rules that:

1. **Allow race reading**: Anyone can read active race data
2. **Restrict race creation**: Only allows creating new races, not overwriting existing ones
3. **Protect race status**: Only race creators can change race status (start/finish race)
4. **Runner data validation**: Validates all runner data fields (distance, pace, time limits)
5. **Prevent data manipulation**: Strict validation prevents cheating (e.g., impossible distances/paces)

## How to Deploy

### Method 1: Firebase Console (Recommended for first time)

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project (`runalong-a0ec3`)
3. Navigate to **Realtime Database** → **Rules** tab
4. Copy the contents of `database.rules.json`
5. Paste into the Rules editor
6. Click **Publish**

### Method 2: Firebase CLI

```bash
# Install Firebase CLI if you haven't already
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in your project (if not already done)
firebase init database

# Deploy the rules
firebase deploy --only database
```

## Security Rules Explanation

### Race Read Access
```json
".read": "data.child('is_active').val() === true"
```
- Anyone can read race data if the race is active
- Inactive races are hidden from all users

### Race Creation
```json
".write": "!data.exists()"
```
- Allows creating new races (when data doesn't exist yet)
- Prevents overwriting existing races

### Status Updates
```json
".write": "data.parent().child('creator_id').val() === $runnerId"
```
- Only the race creator can change race status
- Prevents non-creators from starting or finishing races

### Runner Data Validation

**Distance Limits** (0 - 100km max):
```json
"distance": {
  ".validate": "newData.isNumber() && newData.val() >= 0 && newData.val() <= 100000"
}
```

**Pace Limits** (0 - 60 min/km max):
```json
"pace": {
  ".validate": "newData.isNumber() && newData.val() >= 0 && newData.val() <= 60"
}
```
- Prevents impossibly fast paces (< 0 min/km)
- Prevents unrealistic slow paces (> 60 min/km = 1 hour per kilometer)

**Elapsed Time** (24 hours max):
```json
"elapsed_time": {
  ".validate": "newData.isNumber() && newData.val() >= 0 && newData.val() <= 86400"
}
```

**Coordinates Validation**:
- Latitude: -90 to 90 degrees
- Longitude: -180 to 180 degrees

**Name Validation**:
- Must be a non-empty string
- Maximum 50 characters

## Testing the Rules

After deploying, test the rules:

### Test 1: Read Active Race ✅
```javascript
// Should succeed
firebase.database().ref('races/ABC123').once('value');
```

### Test 2: Try to Overwrite Existing Race ❌
```javascript
// Should fail
firebase.database().ref('races/ABC123').set({...});
```

### Test 3: Try Invalid Distance ❌
```javascript
// Should fail (distance > 100km)
firebase.database().ref('races/ABC123/runners/runner1/distance').set(150000);
```

### Test 4: Try Invalid Pace ❌
```javascript
// Should fail (negative pace)
firebase.database().ref('races/ABC123/runners/runner1/pace').set(-5);
```

## Important Notes

### Current Limitations

⚠️ **No Authentication**: The current rules don't use Firebase Authentication. This means:
- Anyone can create a race
- Anyone can join any race
- Runners can update any runner's data (including others)

### Recommended: Add Firebase Authentication

For production, you should add Firebase Authentication:

1. Enable Firebase Authentication in your project
2. Update rules to use `auth.uid`:

```json
"runners": {
  "$runnerId": {
    ".write": "auth != null && auth.uid === $runnerId"
  }
}
```

3. Update the app to use authentication:
   - Sign in users anonymously or with email
   - Use `auth.uid` as runner ID instead of generated ID

### Why Authentication Matters

Without auth:
- Malicious users could manipulate other runners' data
- No way to enforce "one runner per user"
- Can't implement features like race history, profiles

With auth:
- Each user has a unique, verified ID
- Users can only update their own data
- Enables advanced features (history, achievements, friends)

## Monitoring & Security

### Enable Security Monitoring

1. Go to Firebase Console → Realtime Database
2. Click **Usage** tab
3. Monitor for:
   - Unusual read/write patterns
   - Failed write attempts (rule violations)
   - Bandwidth spikes

### Regular Audits

Review your rules periodically:
- Check for new edge cases
- Update limits based on real usage
- Add logging for suspicious activity

## Emergency: Disable Access

If you detect abuse:

```json
{
  "rules": {
    ".read": false,
    ".write": false
  }
}
```

This locks down the entire database immediately.

## Next Steps

1. ✅ Deploy these rules to Firebase
2. ⚠️ Test with your app to ensure everything works
3. 📝 Consider adding Firebase Authentication
4. 🔍 Set up monitoring and alerts
5. 📚 Update your team about the security rules

## Questions?

For Firebase Security Rules documentation:
- [Official Docs](https://firebase.google.com/docs/database/security)
- [Rules Playground](https://firebase.google.com/docs/database/security/rules-playground)
- [Best Practices](https://firebase.google.com/docs/database/security/best-practices)
