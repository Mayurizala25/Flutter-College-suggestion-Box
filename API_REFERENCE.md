# API Documentation - Role-Based System

## ComplaintController Reference

The shared controller for all complaint operations across the app.

### Constructor

```dart
final controller = ComplaintController();
```

---

## Create Methods

### createComplaint()

Create a new complaint.

**Signature**:

```dart
Future<String> createComplaint({
  required String userId,
  required String name,
  required String title,
  required String description,
  required String phone,
  required String category,
  File? image,
  File? video,
  bool anonymous = false,
  String priority = 'Low',
}) → Future<String>
```

**Parameters**:
| Name | Type | Required | Description |
|------|------|----------|-------------|
| userId | String | Yes | Current user UID from Firebase Auth |
| name | String | Yes | Submitter's name |
| title | String | Yes | Complaint title |
| description | String | Yes | Full description |
| phone | String | Yes | Contact phone |
| category | String | Yes | "Student", "Teacher", "Facility", "Other" |
| image | File | No | Optional image (not used currently) |
| video | File | No | Optional video (not used currently) |
| anonymous | bool | No | Submit anonymously (default: false) |
| priority | String | No | "Low", "Medium", "High" (default: "Low") |

**Returns**: Document ID of created complaint

**Example**:

```dart
final complaintId = await controller.createComplaint(
  userId: FirebaseAuth.instance.currentUser!.uid,
  name: "John Doe",
  title: "Broken WiFi",
  description: "WiFi is down in block A",
  phone: "9876543210",
  category: "Facility",
  priority: "High",
);
print("Created: $complaintId");
```

**Throws**: FirebaseException on failure

---

## Read Methods

### streamComplaints()

Get stream of all complaints (Admin only).

**Signature**:

```dart
Stream<List<Complaint>> streamComplaints({
  String? status,
  String? category,
  int limit = 50,
}) → Stream<List<Complaint>>
```

**Parameters**:
| Name | Type | Default | Description |
|------|------|---------|-------------|
| status | String? | null | Filter: "Pending", "Reviewed", "Resolved", "Rejected" |
| category | String? | null | Filter: "Student", "Teacher", "Facility", "Other" |
| limit | int | 50 | Max complaints to return |

**Returns**: Stream of Complaint list (ordered by createdAt DESC)

**Example**:

```dart
// In admin dashboard
StreamBuilder<List<Complaint>>(
  stream: controller.streamComplaints(status: "Pending"),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final complaints = snapshot.data ?? [];
      return ListView.builder(
        itemCount: complaints.length,
        itemBuilder: (context, index) {
          return ComplaintTile(complaints[index]);
        },
      );
    }
    return CircularProgressIndicator();
  },
)
```

---

### streamUserComplaints()

Get stream of user's own complaints (User only).

**Signature**:

```dart
Stream<List<Complaint>> streamUserComplaints({
  required String userId,
  String? status,
  String? category,
  int limit = 50,
}) → Stream<List<Complaint>>
```

**Parameters**:
| Name | Type | Required | Description |
|------|------|----------|-------------|
| userId | String | Yes | User's Firebase UID |
| status | String? | No | Filter by status |
| category | String? | No | Filter by category |
| limit | int | No | Max results (default: 50) |

**Returns**: Stream of user's own Complaint list

**Example**:

```dart
// In user home screen
StreamBuilder<List<Complaint>>(
  stream: controller.streamUserComplaints(
    userId: FirebaseAuth.instance.currentUser!.uid,
    status: "All Status", // Show all
  ),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final complaints = snapshot.data ?? [];
      return ListView.builder(
        itemCount: complaints.length,
        itemBuilder: (context, index) {
          return UserComplaintTile(complaints[index]);
        },
      );
    }
    return Center(child: CircularProgressIndicator());
  },
)
```

---

### getComplaint()

Get a single complaint by ID (Admin or Owner).

**Signature**:

```dart
Future<Complaint?> getComplaint(String complaintId) → Future<Complaint?>
```

**Parameters**:
| Name | Type | Description |
|------|------|-------------|
| complaintId | String | Document ID from Firestore |

**Returns**: Complaint object or null if not found

**Example**:

```dart
final complaint = await controller.getComplaint("complaint_id_123");
if (complaint != null) {
  print("Title: ${complaint.title}");
  print("Status: ${complaint.status}");
}
```

---

## Update Methods

### updateComplaintStatus()

Update complaint status (Admin only).

**Signature**:

```dart
Future<void> updateComplaintStatus({
  required String complaintId,
  required String status,
}) → Future<void>
```

**Parameters**:
| Name | Type | Description |
|------|------|-------------|
| complaintId | String | Document ID |
| status | String | "Pending", "Reviewed", "Resolved", "Rejected" |

**Example**:

```dart
await controller.updateComplaintStatus(
  complaintId: "complaint_id_123",
  status: "Resolved",
);
// User sees update instantly ✓
```

---

### updateAdminReply()

Add or update admin reply (Admin only).

**Signature**:

```dart
Future<void> updateAdminReply({
  required String complaintId,
  required String reply,
}) → Future<void>
```

**Parameters**:
| Name | Type | Description |
|------|------|-------------|
| complaintId | String | Document ID |
| reply | String | Admin's response text |

**Example**:

```dart
await controller.updateAdminReply(
  complaintId: "complaint_id_123",
  reply: "We've fixed the WiFi issue. Please restart your device.",
);
// User sees reply instantly ✓
```

---

## Statistics Methods

### getCounts()

Get complaint counts by status.

**Signature**:

```dart
Future<Map<String, int>> getCounts() → Future<Map<String, int>>
```

**Returns**: Map with keys: "Pending", "Reviewed", "Resolved", "Rejected"

**Example**:

```dart
final counts = await controller.getCounts();
print("Pending: ${counts['Pending']}");
print("Resolved: ${counts['Resolved']}");
print("Total: ${counts.values.reduce((a, b) => a + b)}");
```

**Use in Dashboard**:

```dart
FutureBuilder<Map<String, int>>(
  future: controller.getCounts(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final counts = snapshot.data ?? {};
      return Row(
        children: [
          StatCard("Pending", counts['Pending'] ?? 0),
          StatCard("Reviewed", counts['Reviewed'] ?? 0),
          StatCard("Resolved", counts['Resolved'] ?? 0),
          StatCard("Rejected", counts['Rejected'] ?? 0),
        ],
      );
    }
    return CircularProgressIndicator();
  },
)
```

---

## Alias Methods

### create()

Alias for `createComplaint()` - same parameters and returns.

```dart
final id = await controller.create(
  userId: uid,
  name: name,
  title: title,
  description: description,
  phone: phone,
  category: category,
);
```

### stream()

Alias for `streamComplaints()` - same parameters and returns.

```dart
final stream = controller.stream(
  status: "Pending",
  category: "Facility",
);
```

---

## Error Handling

All methods throw `FirebaseException` on error.

```dart
try {
  await controller.updateComplaintStatus(
    complaintId: id,
    status: "Resolved",
  );
} on FirebaseException catch (e) {
  print("Error: ${e.message}");
  // Handle specific error codes
  if (e.code == 'permission-denied') {
    print("You don't have permission");
  }
}
```

---

## Complaint Model Reference

### Complaint Class

**Properties**:

```dart
class Complaint {
  final String id;              // Document ID
  final String userId;          // Creator's UID
  final String name;            // Submitter name
  final String title;           // Complaint title
  final String description;     // Full text
  final String phone;           // Contact number
  final String category;        // Type
  final String imageUrl;        // Image URL
  final String videoUrl;        // Video URL
  final String status;          // Current state
  final String adminReply;      // Admin response
  final Timestamp createdAt;    // Creation time
  final Timestamp? updatedAt;   // Last update time
  final int likes;              // Like count
  final String priority;        // Importance
  final bool anonymous;         // Anonymous flag
}
```

**Methods**:

```dart
// Convert to map (for database)
Map<String, dynamic> toMap()

// Create from map
factory Complaint.fromMap(Map<String, dynamic> data, {String id = ''})

// Create from Firestore document
factory Complaint.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc)
```

---

## Real-Time Example

### Complete User Flow

```dart
class ComplaintForm extends StatefulWidget {
  @override
  State<ComplaintForm> createState() => _ComplaintFormState();
}

class _ComplaintFormState extends State<ComplaintForm> {
  final controller = ComplaintController();
  final formKey = GlobalKey<FormState>();

  final nameCtrl = TextEditingController();
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();

  String selectedCategory = 'Student';

  Future<void> submitComplaint() async {
    if (!formKey.currentState!.validate()) return;

    try {
      final complaintId = await controller.createComplaint(
        userId: FirebaseAuth.instance.currentUser!.uid,
        name: nameCtrl.text,
        title: titleCtrl.text,
        description: descCtrl.text,
        phone: phoneCtrl.text,
        category: selectedCategory,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Complaint created: $complaintId")),
      );

      // Clear form
      nameCtrl.clear();
      titleCtrl.clear();
      descCtrl.clear();
      phoneCtrl.clear();

    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.message}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          TextFormField(
            controller: nameCtrl,
            decoration: InputDecoration(labelText: 'Name'),
            validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
          ),
          TextFormField(
            controller: titleCtrl,
            decoration: InputDecoration(labelText: 'Title'),
            validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
          ),
          TextFormField(
            controller: descCtrl,
            decoration: InputDecoration(labelText: 'Description'),
            maxLines: 3,
            validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
          ),
          TextFormField(
            controller: phoneCtrl,
            decoration: InputDecoration(labelText: 'Phone'),
            validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
          ),
          DropdownButton<String>(
            value: selectedCategory,
            items: ['Student', 'Teacher', 'Facility', 'Other']
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => selectedCategory = v ?? 'Student'),
          ),
          ElevatedButton(
            onPressed: submitComplaint,
            child: Text('Submit'),
          ),
        ],
      ),
    );
  }
}
```

---

## Status Workflow

```
User creates with "Pending" status
         ↓
Admin reviews → changes to "Reviewed"
         ↓
Two paths:
    ├─ Problem fixed → "Resolved"
    └─ Can't fix → "Rejected"

User sees status change in real-time ✓
```

---

## Best Practices

1. **Always check role before operations**

   ```dart
   if (AppSession.current?.role == UserRole.admin) {
     // Admin operations
   }
   ```

2. **Use streams for real-time UI**

   ```dart
   StreamBuilder<List<Complaint>>(
     stream: controller.streamComplaints(),
     builder: (context, snapshot) { ... }
   )
   ```

3. **Handle errors gracefully**

   ```dart
   try {
     await controller.updateComplaintStatus(...);
   } on FirebaseException catch (e) {
     showErrorDialog(e.message);
   }
   ```

4. **Dispose controllers**
   ```dart
   @override
   void dispose() {
     nameController.dispose();
     titleController.dispose();
     super.dispose();
   }
   ```

---

## See Also

- `Complaint` model in `lib/models/complaint_model.dart`
- `FirestoreService` in `lib/services/firestore_service.dart`
- `AuthService` in `lib/screen/user/auth_service.dart`
- `ROLE_BASED_SYSTEM.md` for architecture overview
