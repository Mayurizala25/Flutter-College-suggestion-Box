# Role-Based Flutter + Firebase System

## System Overview

This is a complete role-based complaint management system with three user roles: Student, Admin, and Super Admin. All roles use the same backend and UI theme with role-based navigation.

---

## Architecture

### 1. Database Schema

#### Users Collection

```
users/{uid}
├── uid: string
├── name: string
├── email: string
├── role: string (student | admin | super)
└── updatedAt: timestamp
```

#### Complaints Collection

```
complaints/{complaintId}
├── userId: string (reference to user who created)
├── name: string
├── title: string
├── description: string
├── phone: string
├── category: string (Student | Teacher | Facility | Other)
├── imageUrl: string
├── videoUrl: string
├── status: string (Pending | Reviewed | Resolved | Rejected)
├── adminReply: string
├── createdAt: timestamp
├── updatedAt: timestamp
├── likes: integer
├── priority: string (Low | Medium | High)
└── anonymous: boolean
```

---

## User Roles & Navigation

### Role Assignment

- **Student**: Default role for signup, assigned on user creation
- **Admin**: Hardcoded email `admin@rku.ac.in` with password `admin123`
- **Super Admin**: Hardcoded email `super@rku.ac.in` with password `super123`

### Login Flow

1. User selects role (Student, Admin, or Super Admin)
2. System validates credentials
3. Role is checked in Firestore `users` collection
4. Navigation based on role:
   - **Student** → `HomeScreen` (User side)
   - **Admin** → `AdminDashboard`
   - **Super Admin** → `SuperAdminDashboard`

---

## Features

### User (Student) Features

✅ Submit complaints with:

- Title, description, category
- Phone number, name (or anonymous)
- Optional media (images/videos)

✅ View own complaints with:

- Real-time status updates
- Admin replies
- Status flow: Pending → Reviewed → Resolved/Rejected

✅ Filter complaints by:

- Status
- Category
- Custom search

### Admin Features

✅ View ALL complaints (real-time)

✅ Filter complaints by:

- Status (Pending, Reviewed, Resolved, Rejected)
- Category (Student, Teacher, Facility, Other)
- Search by title/name

✅ Update complaint:

- Status (change workflow state)
- Admin Reply (provide feedback to student)

✅ Dashboard Statistics:

- Total complaints count
- Pending count
- Reviewed count
- Resolved count
- Rejected count

### Super Admin Features

✅ Same as Admin (oversight capabilities)
✅ Delete capability (only role that can)
✅ Darker gradient for distinction

---

## Controller Structure

### ComplaintController (Shared)

```dart
// Create complaint
Future<String> createComplaint({...})

// Stream all complaints (admin)
Stream<List<Complaint>> streamComplaints({
  String? status,
  String? category,
  int limit = 50,
})

// Stream user's own complaints
Stream<List<Complaint>> streamUserComplaints({
  required String userId,
  String? status,
  String? category,
  int limit = 50,
})

// Update status (admin)
Future<void> updateComplaintStatus({
  required String complaintId,
  required String status,
})

// Update admin reply (admin)
Future<void> updateAdminReply({
  required String complaintId,
  required String reply,
})

// Get complaint counts
Future<Map<String, int>> getCounts()

// Get single complaint
Future<Complaint?> getComplaint(String complaintId)
```

---

## Real-Time Updates

All screens use Firestore streams for real-time synchronization:

- **Users see updates instantly** when admin updates status/reply
- **Admins see new complaints instantly** as they're created
- **Statistics update automatically** as complaints change status

---

## Authentication Flow

### Screen-Level Auth Service (`lib/screen/user/auth_service.dart`)

```dart
enum UserRole { student, admin, superAdmin }

class UserSession {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
}

class AppSession {
  static UserSession? current; // Holds current user
}
```

#### Methods

- `signUpStudent()` - New student registration
- `loginWithEmailPassword()` - Email/password login
- `signInWithGoogle()` - OAuth (students only)
- `signOut()` - Logout with cleanup

#### Login Logic

1. Validate credentials
2. Check Firestore for stored role
3. Compare with selected role
4. Save to `AppSession.current`
5. Route based on role

---

## Navigation Routes

```dart
class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home'; // User HomeScreen
  static const String adminDashboard = '/admin-dashboard';
  static const String superAdminDashboard = '/super-admin-dashboard';
}
```

### Root Router (`RootRouter`)

- Checks Firebase auth state
- Retrieves role from `AppSession.current`
- Routes to appropriate screen

---

## Firestore Security Rules

### Key Rules

1. **Users Collection**
   - Read: Self + Admins
   - Write: Server-only (no client writes)

2. **Complaints Collection**
   - **Admins**: Read all, update all, Super Admin can delete
   - **Students**:
     - Read: Own complaints only
     - Create: Own complaints
     - Update: Cannot update status or reply

3. **Role-Based Access**
   - `isAdmin()` - Check role field in users collection
   - `isSuperAdmin()` - Super admin role only
   - `isStudent()` - Student role only

---

## File Structure

```
lib/
├── main.dart (Role-based navigation)
├── controllers/
│   └── complaint_controller.dart (Shared controller)
├── models/
│   ├── complaint_model.dart
│   └── user_model.dart
├── services/
│   ├── firestore_service.dart (CRUD + counting)
│   ├── storage_service.dart
│   └── auth_service.dart (lib/services)
├── screen/
│   ├── home_screen.dart (User side)
│   ├── admin/
│   │   ├── admin_dashboard.dart (Firebase-connected)
│   │   └── super_admin_dashboard.dart
│   └── user/
│       ├── auth_service.dart (Screen-level auth)
│       ├── login_screen.dart
│       ├── signup_screen.dart
│       └── ...
└── utils/
    └── app_routes.dart
```

---

## Key Credentials

### Test Accounts

| Role        | Email           | Password        |
| ----------- | --------------- | --------------- |
| Admin       | admin@rku.ac.in | admin123        |
| Super Admin | super@rku.ac.in | super123        |
| Student     | (any signup)    | (set on signup) |

---

## UI Theme (Maintained)

- **Primary Color**: Red (#B71C1C - #E53935 gradient)
- **Super Admin Color**: Darker Red (#8B0000 - #B71C1C gradient)
- **Background**: Light gray (#F4F6FA)
- **Cards**: White with shadow
- **Status Colors**:
  - Pending: Orange
  - Reviewed: Blue
  - Resolved: Green
  - Rejected: Red

---

## Real-Time Data Flow

### User Submits Complaint

```
User Form → ComplaintController.create()
         → Firestore collection/complaints
         → Admin sees instantly (StreamBuilder)
```

### Admin Updates Status

```
Admin Dialog → ComplaintController.updateComplaintStatus()
           → Firestore update
           → User sees instantly (StreamBuilder)
```

### Admin Updates Reply

```
Admin TextField → ComplaintController.updateAdminReply()
              → Firestore update
              → User sees instantly (StreamBuilder)
```

---

## Performance Optimizations

1. **Filtering**
   - Status/Category filters done in controller
   - Reduces data on wire

2. **Pagination**
   - Limit parameter (default 50)
   - Prevents loading too much data

3. **Counts**
   - Cached in dashboard
   - Refreshed on demand

4. **Streams**
   - Only stream necessary data
   - Use where() queries in Firestore

---

## Error Handling

### Authentication Errors

- Invalid credentials
- Email not found
- Role mismatch
- Account not verified (if enabled)

### Firestore Errors

- Permission denied (role-based)
- Network errors
- Document not found

All errors displayed in user-friendly dialogs.

---

## Testing Checklist

- [ ] Student can signup
- [ ] Admin/Super Admin can login
- [ ] Logout works for all roles
- [ ] Student sees HomeScreen after login
- [ ] Admin sees AdminDashboard after login
- [ ] Super Admin sees SuperAdminDashboard after login
- [ ] Student can create complaint
- [ ] Admin sees new complaint in real-time
- [ ] Admin can update status
- [ ] Student sees status update in real-time
- [ ] Admin can add reply
- [ ] Student sees reply in real-time
- [ ] Filters work (status, category, search)
- [ ] Counts update correctly
- [ ] Security rules prevent unauthorized access
- [ ] Navigation routes correctly
- [ ] UI theme consistent across all screens

---

## Deployment Notes

1. **Firebase Console**
   - Deploy firestore.rules using CLI
   - Enable Firestore
   - Set up storage buckets (optional)

2. **CLI Deployment**

   ```bash
   firebase deploy --only firestore:rules
   ```

3. **App Distribution**
   - Google Play (iOS/Android)
   - FirebaseDistribution (testing)

---

## Future Enhancements

- [ ] Notification system (admins when new complaint)
- [ ] Email notifications for students (status updates)
- [ ] Bulk export complaints to CSV
- [ ] Advanced analytics dashboard
- [ ] Complaint categories management
- [ ] Auto-reply templates for admins
- [ ] Mobile push notifications
- [ ] Dark mode support

---

## Troubleshooting

### User can't login

- Check email/password
- Verify user exists in Firestore
- Check role field is set correctly

### Real-time updates not working

- Verify Firestore permissions
- Check network connectivity
- Ensure streams are properly built

### Admin changes not visible to user

- Refresh user's complaint stream
- Check Firestore rules (write permission)
- Verify data is actually updated in Firestore

---

## Support

For issues or questions, check:

1. Firestore console for data
2. Firebase authentication logs
3. Console logs in Flutter/Dart
