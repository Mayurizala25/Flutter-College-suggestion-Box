# 🏗️ Authentication System Architecture

## System Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         FLUTTER AUTH SYSTEM                              │
└─────────────────────────────────────────────────────────────────────────┘

┌──────────────────────┐
│   UI LAYER           │  ← User Interfaces
├──────────────────────┤
│ • SplashScreen       │
│ • OnboardingScreen   │
│ • LoginScreen        │
│ • SignupScreen       │
│ • HomeScreen         │
│ • AdminDashboard     │
│ • SuperAdminDash...  │
└─────────────┬────────┘
              │
              │ Uses
              ▼
┌──────────────────────────────────┐
│   AUTH SERVICE LAYER             │  ← Business Logic
├──────────────────────────────────┤
│ • signUpStudent()                │
│ • loginWithEmailPassword()       │
│ • signInWithGoogle()             │
│ • resendVerificationEmail()      │
│ • sendPasswordResetLink()        │
│ • signOut()                      │
│ • roleErrorMessage()             │
└─────────────┬─────────┬──────────┘
              │         │
      Firebase│         │Google
     Auth     │         │Sign-In
              ▼         ▼
┌──────────────────────────────────┐
│   EXTERNAL SERVICES              │  ← Firebase & OAuth
├──────────────────────────────────┤
│ • Firebase Authentication        │
│ • Email Verification             │
│ • Google OAuth 2.0               │
│ • Firestore Database             │
└──────────────────────────────────┘

┌──────────────────────────────────┐
│   SESSION MANAGEMENT             │  ← Global State
├──────────────────────────────────┤
│ • AppSession.current             │
│ • UserSession (immutable)        │
│ • UserRole (enum)                │
└──────────────────────────────────┘
```

---

## Data Flow Diagram

### Student Signup Flow

```
┌────────────────┐
│ SignupScreen   │
│  User enters:  │
│  • Name        │
│  • Email       │
│  • Password    │
└────────┬───────┘
         │
         ▼ Tap "Create"
┌────────────────────────┐
│  Validation Check      │
│  • Not empty?          │
│  • Email format valid? │
│  • Passwords match?    │
└────────┬───────────────┘
         │ ✓ Valid
         ▼
┌────────────────────────┐
│  authService.          │
│  signUpStudent(...)    │
└────────┬───────────────┘
         │
         ▼ Firebase Call
┌──────────────────────────┐
│  Firebase Auth           │
│  createUserWith...()     │
│  ├─ Create user          │
│  ├─ Set display name     │
│  └─ Return uid           │
└────────┬─────────────────┘
         │ ✓ Success
         ▼
┌──────────────────────────┐
│  Send Verification Email │
│  user.sendEmailVerifi... │
└────────┬─────────────────┘
         │
         ▼
┌──────────────────────────┐
│  Sign Out & Clear        │
│  _auth.signOut()         │
│  AppSession.clear()      │
└────────┬─────────────────┘
         │
         ▼
┌──────────────────────────┐
│ Return to LoginScreen    │
│ Show success message ✓   │
└──────────────────────────┘
```

### Student Login Flow

```
┌────────────────┐
│ LoginScreen    │
│ Role: Student  │
│ Email: ___     │
│ Password: ___  │
└────────┬───────┘
         │
         ▼ Tap "Login"
┌───────────────────────┐
│  Input Validation     │
│  • Email not empty?   │
│  • Password not empty?│
└────────┬──────────────┘
         │ ✓ Valid
         ▼
┌───────────────────────────────┐
│ authService.                  │
│ loginWithEmailPassword(...)   │
│ selectedRole: Student         │
└────────┬──────────────────────┘
         │
         ▼ Firebase Call
┌───────────────────────────────┐
│ Firebase Auth                 │
│ signInWithEmailAndPassword()  │
│ ├─ Authenticate user          │
│ ├─ Get user object            │
│ └─ Return credentials         │
└────────┬──────────────────────┘
         │ ✓ Success
         ▼
┌───────────────────────────────┐
│ Check Email Verified?         │
│ if (!user.emailVerified)      │
└────────┬──────────────────────┘
         │
    ┌────┴─────────────────┐
    │ NO                   │ YES
    ▼                      ▼
┌──────────────┐    ┌──────────────┐
│ Resend Email │    │ Create       │
│ Sign out     │    │ UserSession  │
│ Throw error  │    │ Set          │
│              │    │ AppSession.. │
└──────────────┘    │ Return       │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ HomeScreen   │
                    │ ✓ Logged in  │
                    └──────────────┘
```

### Admin Login Flow

```
┌────────────────┐
│ LoginScreen    │
│ Role: Admin    │
│ Email: ___     │
│ Password: ___  │
└────────┬───────┘
         │
         ▼ Tap "Login"
┌───────────────────────┐
│  Input Validation     │
│  • Email not empty?   │
│  • Password not empty?│
└────────┬──────────────┘
         │ ✓ Valid
         ▼
┌────────────────────────────┐
│ loginWithEmailPassword(...) │
│ selectedRole: Admin        │
└────────┬───────────────────┘
         │
         ▼ Check hardcoded
┌────────────────────────────┐
│ Verify Credentials         │
│ email == admin@rku.ac.in?  │
│ password == admin123?      │
└────────┬───────────────────┘
         │
    ┌────┴────────────────┐
    │ NO               │ YES
    ▼                 ▼
┌──────────┐    ┌──────────────┐
│ Throw    │    │ Create       │
│ Error    │    │ UserSession: │
│          │    │ • uid:       │
│          │    │   admin-...  │
│          │    │ • role:      │
│          │    │   admin      │
│          │    │ Set          │
│          │    │ AppSession.. │
└──────────┘    │ Return       │
                └──────┬───────┘
                       │
                       ▼
                ┌──────────────┐
                │ AdminDash    │
                │ ✓ Logged in  │
                └──────────────┘
```

### Google Sign-In Flow

```
┌────────────────┐
│ LoginScreen    │
│ Role: Student  │
└────────┬───────┘
         │
         ▼ Tap "Google Sign-In"
┌──────────────────────┐
│ authService.         │
│ signInWithGoogle()   │
└────────┬─────────────┘
         │
         ▼
┌──────────────────────────┐
│ GoogleSignIn.signIn()    │
│ ├─ Launch Google dialog  │
│ └─ Get auth tokens      │
└────────┬─────────────────┘
         │
    ┌────┴──────────────────┐
    │ User Cancelled        │ Success
    ▼                       ▼
┌──────────────┐    ┌──────────────┐
│ Throw error  │    │ Create       │
│ Cancelled    │    │ Firebase     │
│              │    │ credentials  │
└──────────────┘    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ Firebase Auth│
                    │ signInWith   │
                    │ Credential() │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ Get/Create   │
                    │ Firebase user│
                    │ ├─ uid       │
                    │ ├─ email     │
                    │ └─ name      │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ Create       │
                    │ UserSession  │
                    │ role: student│
                    │ Set          │
                    │ AppSession.. │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ HomeScreen   │
                    │ ✓ Logged in  │
                    └──────────────┘
```

---

## Class Architecture

### UserRole Enum

```
┌──────────────────────┐
│     UserRole         │
├──────────────────────┤
│ • student            │
│ • admin              │
│ • superAdmin         │
└──────────────────────┘
```

### UserSession Class

```
┌─────────────────────────────────────┐
│        UserSession (immutable)      │
├─────────────────────────────────────┤
│ - uid: String                       │ Firebase UID or 'admin-session'
│ - name: String                      │ Display name
│ - email: String                     │ Email address
│ - role: UserRole                    │ Student/Admin/Super Admin
└─────────────────────────────────────┘
```

### AppSession Class

```
┌─────────────────────────────────────┐
│      AppSession (static)            │
├─────────────────────────────────────┤
│ - current: UserSession? (static)    │ Current logged-in user
│                                     │
│ Methods:                            │
│ + clear(): void                     │ Clear session on logout
└─────────────────────────────────────┘
```

### AuthService Class

```
┌────────────────────────────────────────────────────┐
│           AuthService                              │
├────────────────────────────────────────────────────┤
│ Constants:                                         │
│ - adminEmail = 'admin@rku.ac.in'                  │
│ - adminPassword = 'admin123'                      │
│ - superAdminEmail = 'super@rku.ac.in'             │
│ - superAdminPassword = 'super123'                 │
│                                                    │
│ Properties:                                        │
│ - _auth: FirebaseAuth                             │
│ - _googleSignIn: GoogleSignIn                     │
│                                                    │
│ Methods:                                           │
│ + signUpStudent(...): Future<UserSession>         │
│ + loginWithEmailPassword(...): Future<UserSession>│
│ + signInWithGoogle(): Future<UserSession>         │
│ + resendVerificationEmail(...): Future<void>      │
│ + sendPasswordResetLink(...): Future<void>        │
│ + signOut(): Future<void>                         │
│ + roleErrorMessage(...): String                   │
│ - _displayNameFromUser(...): String               │
└────────────────────────────────────────────────────┘
```

---

## State Management Flow

```
┌─────────────────────────────────┐
│  Global: AppSession.current     │
└────────┬────────────────────────┘
         │
         │ Read by all screens
         │
    ┌────┴────┬──────────┬──────────┐
    │          │          │          │
    ▼          ▼          ▼          ▼
┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐
│Home    │ │Admin   │ │Super   │ │...     │
│Screen  │ │Dash    │ │Admin D │ │Screens │
│        │ │        │ │        │ │        │
│Uses:   │ │Uses:   │ │Uses:   │ │        │
│session │ │session │ │session │ │        │
└────────┘ └────────┘ └────────┘ └────────┘

         │
         │ Updated by
         │
    ┌────┴────────────────────┬──────────┐
    │                          │          │
    ▼                          ▼          ▼
┌──────────────┐    ┌──────────────┐ ┌────────┐
│Login/Signup  │    │Google        │ │Logout  │
│Screens       │    │Sign-In       │ │Button  │
│              │    │              │ │        │
│Create        │    │Creates       │ │Clears  │
│UserSession   │    │UserSession   │ │Session │
└──────────────┘    └──────────────┘ └────────┘
```

---

## Dependency Diagram

```
┌───────────────────────────────────────────────────────────┐
│                    Flutter App                             │
└────────────────────┬────────────────────────────────────────┘
                     │
        ┌────────────┼────────────┐
        │            │            │
        ▼            ▼            ▼
    ┌────────┐  ┌────────┐  ┌────────┐
    │Firebase│  │Google  │  │Firestore
    │Auth    │  │SignIn  │  │        │
    └────┬───┘  └───┬────┘  └────┬───┘
         │          │           │
         └──────────┼───────────┘
                    │
        ┌───────────▼───────────┐
        │  AuthService          │
        │  (wrapper layer)      │
        └───────────┬───────────┘
                    │
        ┌───────────┴───────────┐
        │                       │
        ▼                       ▼
    ┌────────┐           ┌────────────┐
    │UI      │           │Global      │
    │Screens │ ◄────────►│AppSession  │
    └────────┘           └────────────┘
```

---

## Error Handling Flow

```
┌─────────────────────────────────────┐
│  Auth Operation                     │
└────────────────┬────────────────────┘
                 │
         ┌───────┴────────┐
         │                │
    ╔════▼═════╗    ╔═════▼════╗
    ║ Success  ║    ║  Error   ║
    ╚═════┬════╝    ╚═════┬════╝
          │               │
          ▼               ▼
    ┌──────────────┐  ┌──────────────────┐
    │Return        │  │Catch             │
    │UserSession   │  │FirebaseAuthExcept│
    │              │  │                  │
    │Update        │  │Check error.code: │
    │AppSession    │  │                  │
    │              │  │• user-not-found  │
    │Navigate      │  │• wrong-password  │
    │To Dashboard  │  │• invalid-email   │
    │              │  │• (others)        │
    └──────────────┘  │                  │
                      ▼                  │
                   ┌──────────────────┐  │
                   │Get user-friendly │  │
                   │message from:     │  │
                   │roleErrorMessage()│  │
                   │                  │  │
                   │Return error msg  │  │
                   └────────┬─────────┘  │
                           │            │
                           └────┬───────┘
                                │
                                ▼
                           ┌──────────────┐
                           │Show SnackBar │
                           │With message  │
                           │              │
                           │User sees:    │
                           │❌ Error text │
                           └──────────────┘
```

---

## Security Architecture

```
┌─────────────────────────────────────────────────────────────┐
│              SECURITY LAYERS                                 │
└─────────────────────────────────────────────────────────────┘

Layer 1: Input Validation
├─ Empty check
├─ Email format validation
├─ Password length check (6+)
└─ Password matching

Layer 2: Firebase Authentication
├─ Secure credential storage
├─ Encrypted password transmission
├─ Session token management
└─ Email verification requirement

Layer 3: Error Message Safety
├─ No sensitive data in errors
├─ Generic "Invalid credentials" messages
├─ Don't reveal user existence
└─ User-friendly messages

Layer 4: Session Management
├─ Global session cleared on logout
├─ Session timeout (Firebase handles)
├─ Secure token storage (Firebase)
└─ No password storage anywhere

Layer 5: External Services
├─ Firebase Security Rules
├─ Google OAuth 2.0
├─ HTTPS encryption
└─ Rate limiting (Firebase)
```

---

## File Dependencies

```
main.dart
    │
    ├─► firebase_options.dart
    │
    └─► screen/user/splash_screen.dart
            │
            ├─► onboarding_screen.dart
            │
            └─► login_screen.dart
                    │
                    ├─► auth_service.dart
                    │   ├─► firebase_auth
                    │   └─► google_sign_in
                    │
                    ├─► signup_screen.dart
                    │   └─► auth_service.dart
                    │
                    └─► dashboard/
                            ├─► admin_dashboard.dart
                            ├─► super_admin_dashboard.dart
                            └─► student_dashboard.dart
                                    └─► home_screen.dart
                                        └─► auth_service.dart
```

---

## Performance Considerations

```
┌──────────────────────────────────────────────┐
│  Performance Optimization Points             │
├──────────────────────────────────────────────┤
│                                              │
│ 1. Input Validation                          │
│    └─ Validate before Firebase call          │
│    └─ Prevents unnecessary network request   │
│                                              │
│ 2. Loading States                            │
│    └─ Disable button during request          │
│    └─ Show progress indicator                │
│    └─ Prevents double-submit                 │
│                                              │
│ 3. Mounted Check                             │
│    └─ Check mounted before setState          │
│    └─ Prevents memory leaks                  │
│                                              │
│ 4. Resource Cleanup                          │
│    └─ Dispose TextEditingControllers         │
│    └─ Cancel Firebase listeners              │
│    └─ Clear sensitive data                   │
│                                              │
│ 5. Caching                                   │
│    └─ Cache user session (AppSession)        │
│    └─ Avoid repeated Firebase calls          │
│    └─ Store role-based navigation decisions  │
│                                              │
└──────────────────────────────────────────────┘
```

---

## Testing Architecture

```
┌─────────────────────────────────────────────────────┐
│            TEST COVERAGE MAP                        │
├─────────────────────────────────────────────────────┤
│                                                     │
│ Unit Tests:                                         │
│ ├─ AuthService.loginWithEmailPassword()            │
│ ├─ AuthService.signUpStudent()                     │
│ ├─ AuthService.roleErrorMessage()                  │
│ └─ UserRole enum values                            │
│                                                     │
│ Widget Tests:                                       │
│ ├─ LoginScreen rendering                           │
│ ├─ SignupScreen validation                         │
│ ├─ Role selection UI                               │
│ └─ Error message display                           │
│                                                     │
│ Integration Tests:                                  │
│ ├─ Student signup → login flow                     │
│ ├─ Admin login flow                                │
│ ├─ Google Sign-In flow                             │
│ └─ Navigation after authentication                 │
│                                                     │
│ Manual Tests:                                       │
│ ├─ Real Firebase connection                        │
│ ├─ Email verification receipt                      │
│ ├─ Google Sign-In on physical device               │
│ └─ Network error handling                          │
│                                                     │
└─────────────────────────────────────────────────────┘
```

---

This architecture ensures:

- ✅ Clean separation of concerns
- ✅ Secure authentication
- ✅ Easy maintenance
- ✅ Scalable design
- ✅ Error resilience
- ✅ User-friendly UX
