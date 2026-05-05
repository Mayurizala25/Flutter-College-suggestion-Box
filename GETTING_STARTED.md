# ⚡ Getting Started - Firebase Authentication

## 📦 Pre-requisites

- ✅ Flutter 3.11+ installed
- ✅ Firebase configured (`firebase_options.dart`)
- ✅ Google Sign-In configured (optional, but recommended)
- ✅ Dependencies installed (`flutter pub get`)

## 🚀 Quick Setup

### 1. **Start the App**

```bash
cd d:\flutter\suggestion_box
flutter pub get
flutter run
```

### 2. **First Time Users**

- App shows **Splash Screen** (2 seconds)
- Then **Onboarding Screen** (features overview)
- Then **Login Screen** (main authentication)

### 3. **Choose Your Path**

#### 🎓 **Option A: Student Signup**

```
1. Tap "Create a student account"
2. Fill in:
   - Full Name: John Doe
   - Email: john@university.edu
   - Password: AnyPass123 (6+ chars)
   - Confirm Password: AnyPass123
3. Tap "Create Student Account"
4. Get success message ✓
5. Check email for verification link
6. Click verification link in email
7. Return to app → Login
8. Enter credentials
9. See HomeScreen ✅
```

#### 🔐 **Option B: Admin Login**

```
1. Stay on Login Screen
2. Select "Admin" role
3. Enter:
   - Email: admin@rku.ac.in
   - Password: admin123
4. Tap "Login as Admin"
5. See AdminDashboard ✅
```

#### 👑 **Option C: Super Admin Login**

```
1. Stay on Login Screen
2. Select "Super Admin" role
3. Enter:
   - Email: super@rku.ac.in
   - Password: super123
4. Tap "Login as Super Admin"
5. See SuperAdminDashboard ✅
```

#### 🌐 **Option D: Google Sign-In**

```
1. Stay on Login Screen
2. Select "Student" role
3. Tap "Continue with Google"
4. Choose your Google account
5. Tap "Allow"
6. Auto-login as student ✅
7. See HomeScreen ✅

⚠️ Note: Requires SHA-1 configuration
Run: keytool -list -v -keystore ~/.android/debug.keystore
```

---

## 📧 Email Verification

### How It Works

1. Student signs up
2. Verification email sent automatically
3. Student checks email (usually 1-2 minutes)
4. Clicks "Verify email" button
5. Returns to app
6. Can now login with verified email

### If Email Not Received

1. Check **spam folder**
2. On login screen:
   - Enter email & password
   - Tap "Resend Verification Email"
   - Check email again

### Email Verification NOT Required For

- Admins (hardcoded login)
- Super Admins (hardcoded login)
- Google Sign-In (auto-verified by Google)

---

## 🔑 Test Accounts

### Student Account

Create your own via signup flow:

- **Email**: any@email.com (must verify)
- **Password**: 6+ characters
- **Verification**: Check email after signup

### Admin Account

- **Email**: admin@rku.ac.in
- **Password**: admin123
- **No verification needed**

### Super Admin Account

- **Email**: super@rku.ac.in
- **Password**: super123
- **No verification needed**

### Google Account

- Use any Google account
- Tap "Continue with Google"
- Automatic student signup

---

## 🎯 Main Screens

### Login Screen

- **Role Selection**: Student / Admin / Super Admin
- **Email Field**: With envelope icon
- **Password Field**: With lock icon + visibility toggle
- **Buttons**:
  - Login button (colored by role)
  - Forgot Password (students)
  - Resend Verification (students)
  - Google Sign-In (students)
  - Sign Up link (students)

### Signup Screen

- **Full Name**: Required
- **Email**: Valid format required
- **Password**: 6+ characters
- **Confirm Password**: Must match
- **Button**: Create Student Account
- **Link**: Return to Login

### HomeScreen (Student)

- Shows user suggestions
- Can submit new suggestions
- Can filter by status
- Logout button

### AdminDashboard

- Review student suggestions
- Manage content
- Dashboard overview
- Logout button

### SuperAdminDashboard

- Full system access
- Advanced management
- Dashboard overview
- Logout button

---

## 🔄 Authentication Flow

```
┌─────────────────┐
│  App Starts     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Splash Screen   │
│ (Shows 2 sec)   │
└────────┬────────┘
         │
         ▼
┌──────────────────────┐
│ Onboarding Screen    │
│ (Optional - Tap Skip)│
└────────┬─────────────┘
         │
         ▼
┌──────────────────────────┐
│    LOGIN SCREEN          │
├──────────────────────────┤
│                          │
│ Select Role:             │
│ ◉ Student   ○ Admin      │
│   ○ Super Admin          │
│                          │
│ Email: [__________]      │
│ Password: [__________]   │
│                          │
│ [LOGIN BUTTON]           │
│ [Google Sign-In]         │
│ [Sign Up / Forgot Pwd]   │
│                          │
└────┬─────┬──────┬────────┘
     │     │      │
     ▼     ▼      ▼
┌─────┐ ┌────┐ ┌──────────┐
│Home │ │Admin│ │Super     │
│Scrn │ │Dash │ │Admin Dash│
└─────┘ └────┘ └──────────┘
```

---

## 🚨 Common Issues & Solutions

### ❌ "Email not verified"

**Solution**: Tap "Resend Verification Email" on login

### ❌ "No account found"

**Solution**: Create account via signup (students only)

### ❌ "Wrong password"

**Solution**: Check caps-lock, try again

### ❌ "Invalid admin credentials"

**Solution**: Use exact email (admin@rku.ac.in, case-sensitive)

### ❌ "Google sign-in failed"

**Solution**: Check SHA-1 configuration in Firebase Console

### ❌ "Network error"

**Solution**: Check internet connection, try again

### ❌ "Email already in use"

**Solution**: Use different email for signup

### ❌ "Password too weak"

**Solution**: Use 6+ characters (try: aB1!xy9)

---

## ⚙️ Firebase Configuration

### Already Configured ✅

- Firebase Authentication
- Email/Password provider
- Google Sign-In provider
- Firebase Firestore
- Firebase Rules

### Manual Setup (If Needed)

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select project: **suggestion_box**
3. Go to **Authentication**
4. Verify providers enabled:
   - ✅ Email/Password
   - ✅ Google
5. Go to **Firestore Database**
6. Verify collection exists:
   - `users/`

---

## 🔐 Security Tips

### Do's ✅

- Use strong passwords (8+ chars, mix of types)
- Keep verification email
- Don't share admin credentials
- Logout when done
- Use HTTPS (Firebase handles)

### Don'ts ❌

- Don't share your password
- Don't use same password everywhere
- Don't enable "Remember me" on public devices
- Don't store passwords in code
- Don't commit .env files

---

## 📱 Features Overview

| Feature              | Student | Admin | Super Admin |
| -------------------- | ------- | ----- | ----------- |
| Signup               | ✅      | ❌    | ❌          |
| Email/Password Login | ✅      | ✅    | ✅          |
| Google Sign-In       | ✅      | ❌    | ❌          |
| Email Verification   | ✅      | ❌    | ❌          |
| Forgot Password      | ✅      | ❌    | ❌          |
| View Suggestions     | ✅      | ✅    | ✅          |
| Submit Suggestions   | ✅      | ❌    | ❌          |
| Review Suggestions   | ❌      | ✅    | ✅          |
| Manage Users         | ❌      | ❌    | ✅          |

---

## 📞 Need Help?

### Documentation Files

1. **AUTHENTICATION_GUIDE.md** - Full technical docs
2. **AUTH_QUICK_REFERENCE.dart** - Code examples
3. **IMPLEMENTATION_SUMMARY.md** - Feature breakdown

### Debugging Steps

1. Check Firebase Console for user records
2. Enable DevTools: `flutter run -d <device> --verbose`
3. Check logcat for errors
4. Verify Firebase configuration
5. Check SHA-1 for Google Sign-In

### Firebase Console

1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Select **suggestion_box** project
3. Check **Authentication** tab for users
4. View **Firestore** for data
5. Check **Storage** if needed

---

## ✨ You're Ready!

Everything is set up and ready to use. Start with:

```bash
flutter run
```

Then choose your authentication method above and start testing! 🎉

---

**Need to make changes?** See [AUTHENTICATION_GUIDE.md](AUTHENTICATION_GUIDE.md)
**Looking for code examples?** See [AUTH_QUICK_REFERENCE.dart](lib/AUTH_QUICK_REFERENCE.dart)
