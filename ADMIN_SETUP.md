# Admin Account Setup - Quick Guide

## 🔐 How to Create Admin Account

### Step 1: Create User in Firebase Authentication

1. Go to Firebase Console: https://console.firebase.google.com/
2. Select your project
3. Go to **Authentication** → **Users** tab
4. Click **Add user**
5. Enter:
   - **Email**: `admin@yellowspa.com` (or your email)
   - **Password**: `Admin123!` (choose a strong password)
6. Click **Add user**
7. **Copy the User UID** (the long string like `abc123xyz...`)

### Step 2: Create User Document in Firestore

1. Go to **Firestore Database** → **Data** tab
2. Click **Start collection** (or find existing `users` collection)
3. **Collection ID**: `users`
4. **Document ID**: Paste the UID you copied from Step 1
5. Click **Next** to add fields:

   **Add these fields:**
   
   | Field | Type | Value |
   |-------|------|-------|
   | `id` | string | (Paste the UID again) |
   | `email` | string | `admin@yellowspa.com` |
   | `name` | string | `Admin User` |
   | `phone` | string | `+1234567890` |
   | `role` | string | `admin` (MUST be lowercase "admin") |
   | `createdAt` | timestamp | (Click clock icon, select timestamp) |

6. Click **Save**

### Step 3: Test Login

1. Open the app
2. Go to Login screen
3. Enter:
   - **Email**: `admin@yellowspa.com`
   - **Password**: `Admin123!`
4. Click **Login**
5. You should see the Admin Dashboard

---

## ⚠️ Important Notes

- **Admin accounts CANNOT be created through the app registration**
- Only customers can register through the app
- Admin accounts must be created manually in Firebase Console
- The `role` field in Firestore MUST be exactly `admin` (lowercase)
- Change the default password after first login!

---

## 🆘 Troubleshooting

### "Login failed" when using admin credentials
- Check that the user exists in **Authentication → Users**
- Verify the Firestore document exists with correct UID
- Ensure `role` field is exactly `admin` (not `Admin` or `ADMIN`)

### App shows customer interface for admin
- The Firestore document might be missing or incorrect
- Check the `role` field in Firestore is exactly `admin`
- Make sure you're using the correct UID as the document ID

---

## 📝 Quick Admin Credentials Reference

**Default Admin Account** (after setup):
- Email: `admin@yellowspa.com`
- Password: `Admin123!`

**⚠️ Change these after first login!**
