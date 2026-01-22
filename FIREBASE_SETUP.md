# Firebase Setup Guide - Yellow Spa App

This guide will help you set up Firebase and Firestore for your Yellow Spa app step by step.

## 📋 Prerequisites

- A Google account
- Flutter project (already created)
- Android Studio or VS Code

---

## 🔥 Step 1: Create Firebase Project

1. **Go to Firebase Console**
   - Open your browser and visit: https://console.firebase.google.com/
   - Sign in with your Google account

2. **Create a New Project**
   - Click **"Add project"** or **"Create a project"**
   - Enter project name: `Yellow Spa` (or any name you prefer)
   - Click **Continue**

3. **Configure Google Analytics (Optional)**
   - You can enable or disable Google Analytics
   - If enabled, select or create an Analytics account
   - Click **Continue** and then **Create project**

4. **Wait for project creation**
   - This takes a few seconds
   - Click **Continue** when done

---

## 📱 Step 2: Add Android App to Firebase

1. **In Firebase Console Dashboard**
   - Click the **Android icon** (or click "Add app" → Android)

2. **Register your app**
   - **Android package name**: `com.example.yellowspa`
     - To verify: Open `android/app/build.gradle.kts` and check `applicationId`
   - **App nickname** (optional): `Yellow Spa Android`
   - **Debug signing certificate SHA-1** (optional): Leave blank for now
   - Click **Register app**

3. **Download google-services.json**
   - Click **Download google-services.json**
   - **IMPORTANT**: Save this file, you'll need it in the next step

4. **Skip the remaining steps** in Firebase Console for now (we'll do them manually)

---

## 📂 Step 3: Add google-services.json to Your Project

1. **Locate your downloaded file**
   - Find the `google-services.json` file you downloaded

2. **Move it to your project**
   - Copy `google-services.json`
   - Paste it into: `android/app/google-services.json`
   - **File structure should be:**
     ```
     yellowspa/
       android/
         app/
           google-services.json  ← Place it here
           build.gradle.kts
           src/
     ```

3. **Verify the file is in the correct location**
   - The path should be exactly: `android/app/google-services.json`

---

## 🔧 Step 4: Update Android Build Files

### 4.1 Update Project-Level build.gradle.kts

1. **Open**: `android/build.gradle.kts`

2. **Find the `dependencies` section in `buildscript`** and add Google Services:

```kotlin
buildscript {
    dependencies {
        // ... existing dependencies ...
        classpath("com.google.gms:google-services:4.4.2")
    }
}
```

3. **If it's already there, you're good!**

### 4.2 Update App-Level build.gradle.kts

1. **Open**: `android/app/build.gradle.kts`

2. **At the top**, add this plugin:
```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")  // Add this line
}
```

3. **If it's already there, you're good!**

---

## 🔐 Step 5: Enable Firebase Authentication

1. **In Firebase Console**
   - Go to **Authentication** (left sidebar)
   - Click **Get started**

2. **Enable Email/Password Sign-in**
   - Click on **Sign-in method** tab
   - Click on **Email/Password**
   - Toggle **Enable** to ON
   - Click **Save**

---

## 💾 Step 6: Set Up Cloud Firestore

1. **In Firebase Console**
   - Go to **Firestore Database** (left sidebar)
   - Click **Create database**

2. **Choose Security Rules**
   - Select **Start in test mode** (for development)
   - Click **Next**

3. **Choose Location**
   - Select a location closest to you (e.g., `us-central`, `europe-west`)
   - Click **Enable**

4. **Wait for database creation** (takes a few minutes)

---

## 🗂️ Step 7: Set Up Firestore Collections and Indexes

### 7.1 Create Collections (Optional - they'll be created automatically)

The app will create these collections automatically when you use them:
- `users` - For user accounts
- `services` - For salon services
- `staff` - For staff members
- `appointments` - For bookings

### 7.2 Create Composite Indexes

1. **Go to Firestore Database** → **Indexes** tab

2. **Click "Create Index"**

3. **Create these indexes:**

   **Index 1: Appointments by User and Date**
   - Collection ID: `appointments`
   - Fields:
     - `userId` (Ascending)
     - `appointmentDate` (Ascending)
     - `createdAt` (Descending)
   - Query scope: Collection
   - Click **Create**

   **Index 2: Appointments by Date**
   - Collection ID: `appointments`
   - Fields:
     - `appointmentDate` (Ascending)
     - `createdAt` (Descending)
   - Query scope: Collection
   - Click **Create**

---

## 📤 Step 8: Set Up Firebase Storage

1. **In Firebase Console**
   - Go to **Storage** (left sidebar)
   - Click **Get started**

2. **Set up Storage Security Rules**
   - Select **Start in test mode**
   - Click **Next**

3. **Choose Storage Location**
   - Select the same location as Firestore
   - Click **Done**

---

## 👤 Step 9: Create Admin Account

**IMPORTANT**: You need to create an admin account manually.

### Option 1: Using Firebase Console (Easiest)

1. **In Firebase Console**
   - Go to **Authentication** → **Users** tab
   - Click **Add user**

2. **Create Admin User**
   - **Email**: `admin@yellowspa.com` (or your preferred email)
   - **Password**: `Admin123!` (or your preferred password)
   - Click **Add user**

3. **Copy the User UID**
   - Click on the newly created user
   - Copy the **UID** (e.g., `abc123xyz...`)

4. **Create User Document in Firestore**
   - Go to **Firestore Database** → **Data** tab
   - Click **Start collection**
   - Collection ID: `users`
   - Document ID: Paste the UID you copied
   - Add these fields:
     ```
     id: [Paste UID]
     email: admin@yellowspa.com
     name: Admin User
     phone: +1234567890
     role: admin
     createdAt: [Use timestamp - click the clock icon and select timestamp]
     ```
   - Click **Save**

### Option 2: Using Flutter App (After Firebase Setup)

After Firebase is configured, the app can create admin accounts if you temporarily enable admin registration, then disable it.

---

## ✅ Step 10: Verify Setup

1. **Run the app**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Test Login**
   - Try logging in with the admin credentials you created
   - Try registering a new customer account

3. **Check Firebase Console**
   - Go to **Authentication** → **Users** - you should see your admin user
   - Go to **Firestore Database** → **Data** - you should see the `users` collection

---

## 🔒 Step 11: Security Rules (Production)

**For Production**, update your Firestore Security Rules:

1. Go to **Firestore Database** → **Rules** tab
2. Replace with these rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Everyone can read services and staff
    match /services/{document=**} {
      allow read: if true;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    match /staff/{document=**} {
      allow read: if true;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Appointments
    match /appointments/{appointmentId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        (resource.data.userId == request.auth.uid ||
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }
  }
}
```

3. Click **Publish**

---

## 📝 Default Admin Credentials

After completing Step 9, your admin credentials will be:

- **Email**: `admin@yellowspa.com` (or whatever you chose)
- **Password**: `Admin123!` (or whatever you chose)

**⚠️ IMPORTANT**: Change these credentials after first login for security!

---

## 🆘 Troubleshooting

### Error: "Failed to load FirebaseOptions"
- Make sure `google-services.json` is in `android/app/` folder
- Run `flutter clean` then `flutter pub get`

### Error: "No Firebase App '[DEFAULT]' has been created"
- Check that Firebase.initializeApp() is being called (it's in main.dart)
- Make sure google-services.json is correctly placed

### Error: "MissingPluginException"
- Run `flutter clean`
- Delete `build` folder
- Run `flutter pub get`
- Restart the app

### Admin Login Not Working
- Verify the user exists in Authentication → Users
- Verify the user document exists in Firestore with `role: "admin"`
- Check that the role field is exactly "admin" (lowercase)

---

## 🎉 Success!

Once you've completed all steps, your app will be fully functional with:
- ✅ User Authentication
- ✅ Admin and Customer Roles
- ✅ Firestore Database
- ✅ Image Storage
- ✅ Real-time Updates

**You're all set!** 🚀
