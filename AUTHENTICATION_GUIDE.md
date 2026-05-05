# Flutter Firebase Authentication System

## Overview

A complete, production-ready authentication system built with Flutter and Firebase with role-based access control.

## Features Implemented

### ✅ Authentication Methods

- **Email/Password Signup** - Students only
- **Email/Password Login** - All roles
- **Google Sign-In** - Students only
- **Email Verification** - Required for students
- **Predefined Admin Credentials** - Hardcoded for security

### ✅ Role-Based System

- **Student** - Regular users with Firebase Authentication
- **Admin** - Predefined email: `admin@rku.ac.in`
- **Super Admin** - Predefined email: `super@rku.ac.in`

### ✅ Role-Based Navigation

- Students → Home Screen
- Admins → Admin Dashboard
- Super Admins → Super Admin Dashboard

### ✅ UI/UX

- Dark red gradient background theme (0xFF8B0000)
- Rounded input fields with icons
- Card-based design
- Loading states with progress indicators
- Error messages with snackbars
- Responsive layout

---

## File Structure

```
lib/
├── screen/
│   ├── user/
│   │   ├── auth_service.dart       # Core authentication logic
│   │   ├── login_screen.dart       # Login UI & logic
│   │   ├── signup_screen.dart      # Signup UI & logic
│   │   ├── splash_screen.dart      # App entry point
│   │   ├── onboarding_screen.dart  # Feature onboarding
│   │   └── submit_suggestion_screen.dart
│   ├── dashboard/
│   │   ├── admin_dashboard.dart    # Admin interface
│   │   ├── super_admin_dashboard.dart
│   │   ├── student_dashboard.dart  # Student interface
│   │   └── dashboard_shell.dart
│   ├── home_screen.dart            # Student home
│   └── suggestion_service.dart
├── main.dart
└── firebase_options.dart
```

---

## Authentication Flow

### Login Flow

```
Splash Screen
    ↓
Onboarding Screen (Optional)
    ↓
Login Screen
    ├── Student Login → Home Screen
    ├── Admin Login → Admin Dashboard
    └── Super Admin Login → Super Admin Dashboard
```

### Signup Flow

```
Login Screen → Signup Screen
    ↓
Enter Name, Email, Password (Students only)
    ↓
Firebase creates account
    ↓
Verification email sent
    ↓
Return to Login
    ↓
Verify email before login
```

---

## Core Classes

### `AuthService`

Main authentication service class.

#### Constants

```dart
static const String adminEmail = 'admin@rku.ac.in';
static const String adminPassword = 'admin123';
static const String superAdminEmail = 'super@rku.ac.in';
static const String superAdminPassword = 'super123';
```

#### Methods

##### Student Signup

```dart
Future<UserSession> signUpStudent({
  required String name,
  required String email,
  required String password,
})
```

- Creates Firebase account
- Sends verification email
- Returns UserSession

##### Email/Password Login

```dart
Future<UserSession> loginWithEmailPassword({
  required String email,
  required String password,
  required UserRole selectedRole,
})
```

- Validates admin credentials (if role is admin/superAdmin)
- Checks email verification (students only)
- Returns UserSession

##### Google Sign-In

```dart
Future<UserSession> signInWithGoogle()
```

- Handles Google authentication
- Creates student account automatically
- Error handling for network/SHA-1 issues

##### Email Verification

```dart
Future<void> resendVerificationEmail({
  required String email,
  required String password,
})
```

- Resends verification email
- Checks email already verified

##### Password Reset

```dart
Future<void> sendPasswordResetLink({required String email})
```

- Sends password reset email

##### Sign Out

```dart
Future<void> signOut()
```

- Signs out from Firebase & Google
- Clears session

### `UserSession`

Stores authenticated user data:

```dart
class UserSession {
  final String uid;        // Firebase UID or 'admin-session'
  final String name;       // Display name
  final String email;      // Email address
  final UserRole role;     // student, admin, or superAdmin
}
```

### `AppSession`

Global session holder:

```dart
class AppSession {
  static UserSession? current;
  static void clear();
}
```

### `UserRole` Enum

```dart
enum UserRole { student, admin, superAdmin }
```

---

## Login Screen Features

### Role Selection

- Choice chips for Student/Admin/Super Admin
- Dynamic role switching

### Email/Password Fields

- Email validation
- Password visibility toggle
- Rounded inputs with icons

### Authentication Actions

- **Login Button** - Authenticate user
- **Forgot Password** - Send reset link
- **Resend Verification** - For unverified emails
- **Google Sign-In** - OAuth authentication (students only)
- **Sign Up Link** - Navigate to signup

### Error Handling

- "No account found" → Suggest signup
- "Wrong password" → Invalid credentials message
- "Email not verified" → Resend verification option
- "Google sign-in failed" → Network/configuration help

---

## Signup Screen Features

### Input Fields

- **Full Name** - Required
- **Email** - Validation
- **Password** - Min 6 characters
- **Confirm Password** - Must match
- Role selector (Students only)

### Validation

- Name: Not empty
- Email: Valid format with @
- Password: Min 6 characters
- Passwords: Must match

### Post-Signup

- Verification email sent
- Auto-redirects to login
- Shows success message

---

## Admin Login

### Predefined Credentials

```
Email: admin@rku.ac.in
Password: admin123

OR

Email: super@rku.ac.in
Password: super123
```

### Security Notes

- **NOT** stored in Firebase
- **NOT** verified via email
- Hardcoded in auth_service.dart
- Change password only in code

### For Production

- Store in secure backend
- Implement proper admin management
- Add admin creation workflows

---

## Error Messages

| Error Code               | Message                     | Action          |
| ------------------------ | --------------------------- | --------------- |
| `user-not-found`         | No account found            | Suggest signup  |
| `wrong-password`         | Invalid email or password   | Show login form |
| `invalid-credential`     | Invalid email or password   | Show login form |
| `email-already-in-use`   | Email already exists        | Show error      |
| `weak-password`          | Password must be 6+ chars   | Show error      |
| `email-not-verified`     | Please verify your email    | Offer resend    |
| `invalid-email`          | Enter valid email           | Show error      |
| `google-sign-in-failed`  | Check Firebase SHA-1 config | Show error      |
| `network-request-failed` | Network error. Try again    | Retry           |

---

## Firebase Setup Requirements

### Collections Needed

```firestore
users/
├── {uid}/
│   ├── name: string
│   ├── email: string
│   ├── role: string (student)
│   └── createdAt: timestamp
```

### Firebase Rules

```firestore
match /users/{userId} {
  allow read: if request.auth.uid == userId;
  allow create: if request.auth.uid == request.resource.data.uid;
  allow update: if request.auth.uid == userId;
}
```

### Google Sign-In Setup

1. Configure Firebase Console with Google OAuth
2. Add Android SHA-1 and iOS Bundle ID
3. Enable Google Sign-In in Firebase Authentication

### Email Verification

- Enabled automatically for student signups
- Required before login
- Resend available on login page

---

## Testing Credentials

### Student

- Create new account via signup screen
- Use any email address
- Password: anything 6+ chars
- Verify email to login

### Admin

```
Email: admin@rku.ac.in
Password: admin123
```

### Super Admin

```
Email: super@rku.ac.in
Password: super123
```

### Google Sign-In

- Click "Continue with Google"
- Must be configured in Firebase Console
- Automatic student account creation

---

## Usage Example

### Check Current Session

```dart
final session = AppSession.current;
if (session != null) {
  print('User: ${session.name}');
  print('Role: ${session.role}');
}
```

### Sign Up Student

```dart
final auth = AuthService();
try {
  await auth.signUpStudent(
    name: 'John Doe',
    email: 'john@example.com',
    password: 'password123',
  );
  // Show success message
} on FirebaseAuthException catch (e) {
  print(auth.roleErrorMessage(e));
}
```

### Login

```dart
final auth = AuthService();
try {
  final session = await auth.loginWithEmailPassword(
    email: 'john@example.com',
    password: 'password123',
    selectedRole: UserRole.student,
  );
  // Navigate to dashboard
} on FirebaseAuthException catch (e) {
  print(auth.roleErrorMessage(e));
}
```

### Sign Out

```dart
final auth = AuthService();
await auth.signOut();
// Navigate to login
```

---

## UI Components

### Input Field Decoration

```dart
InputDecoration _fieldDecoration({
  required String label,
  required IconData icon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: const Color(0xFF8B0000)),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: const Color(0xFFF9F4F4),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
  );
}
```

### Gradient Background

```dart
decoration: const BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF8B0000), Color(0xFF1A0000), Colors.black],
  ),
),
```

### Role Selection

```dart
ChoiceChip(
  label: Text(_roleLabel(role)),
  selected: _selectedRole == role,
  onSelected: (_) => setState(() => _selectedRole = role),
  selectedColor: const Color(0xFF8B0000),
  backgroundColor: Colors.white.withOpacity(0.92),
)
```

---

## Customization

### Change Admin Emails

Edit [auth_service.dart](lib/screen/user/auth_service.dart):

```dart
static const String adminEmail = 'your-admin@email.com';
static const String superAdminEmail = 'your-super@email.com';
```

### Change Colors

Current theme: Dark Red (0xFF8B0000)
Update in login_screen.dart, signup_screen.dart

### Change Error Messages

Edit `roleErrorMessage()` in [auth_service.dart](lib/screen/user/auth_service.dart)

### Remove Onboarding

In main.dart, change:

```dart
home: const SplashScreen(),  // Currently goes to onboarding
// To:
home: const LoginScreen(),   // Direct to login
```

---

## Best Practices

✅ **Do**

- Always check `AppSession.current` before using user data
- Handle `FirebaseAuthException` for all auth operations
- Use `roleErrorMessage()` for user-friendly errors
- Call `dispose()` on TextEditingControllers
- Set `_isLoading` during async operations
- Check `mounted` before setState

❌ **Don't**

- Store passwords anywhere
- Log sensitive user data
- Skip email verification for students
- Use real passwords in code
- Make admin credentials user-changeable
- Ignore Firebase configuration errors

---

## Troubleshooting

### "Google sign-in failed. Check SHA-1"

- Add Android SHA-1 in Firebase Console
- Run: `keytool -list -v -keystore ~/.android/debug.keystore`
- Add iOS Bundle ID in Firebase

### "Email not verified"

- Click "Resend Verification Email" on login
- Check spam folder
- Ensure email is correct

### "Invalid admin credentials"

- Verify email matches exactly (admin@rku.ac.in)
- Check password (case-sensitive)
- Restart app

### "Network error"

- Check internet connection
- Verify Firebase is reachable
- Check firewall/proxy settings

---

## Production Checklist

- [ ] Enable reCAPTCHA in Firebase Console
- [ ] Set up proper Firebase Security Rules
- [ ] Move admin credentials to secure backend
- [ ] Enable app signing (Android)
- [ ] Set up proper error logging
- [ ] Test on physical devices
- [ ] Add rate limiting for login attempts
- [ ] Set up password reset email template
- [ ] Test Google Sign-In with live credentials
- [ ] Add analytics for auth events

---

## Support Files

- **Main App**: [main.dart](lib/main.dart)
- **Firebase Config**: [firebase_options.dart](lib/firebase_options.dart)
- **Student Home**: [home_screen.dart](lib/screen/home_screen.dart)
- **Dashboards**: [dashboard/](lib/screen/dashboard/)

---

## License

This authentication system is part of the College Suggestion Box project.
