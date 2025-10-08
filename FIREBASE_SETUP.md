# Firebase Configuration Files

This project uses Firebase for backend services. To run this project, you'll need to:

## 1. Create a Firebase Project

1. Go to the [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or use an existing one
3. Enable the following services:
   - Authentication (Email/Password)
   - Firestore Database
   - Storage (optional, for future features)

## 2. Download Configuration Files

### For Android:
1. In the Firebase Console, go to Project Settings
2. Add an Android app with the package name `com.example.pocket_pilot`
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`

### For iOS:
1. In the Firebase Console, go to Project Settings
2. Add an iOS app with the bundle ID `com.example.pocketPilot`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/GoogleService-Info.plist`

### For Web:
1. In the Firebase Console, go to Project Settings
2. Add a Web app
3. Copy the Firebase configuration object
4. Create `web/firebase-config.js` with the configuration

## 3. Setup Firestore Rules

In the Firebase Console, go to Firestore Database > Rules and replace with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own user document
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Users can only access their own expenses
    match /expenses/{document} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.user_id;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.user_id;
    }
    
    // Users can only access their own income
    match /income/{document} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.user_id;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.user_id;
    }
    
    // Users can only access their own budgets
    match /budgets/{document} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.user_id;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.user_id;
    }
    
    // Users can only access their own categories
    match /categories/{document} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.user_id;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.user_id;
    }
  }
}
```

## 4. Enable Authentication

1. In the Firebase Console, go to Authentication
2. Go to Sign-in method tab
3. Enable "Email/Password" provider

## 5. Create Firestore Indexes

The app may require some composite indexes. Firebase will prompt you to create them when needed, or you can create them manually in the Firestore Console.

## 6. Run the App

After completing the above steps, you can run:

```bash
flutter pub get
flutter run
```

The app will now use Firebase as the backend instead of a REST API.