# Complete Integration Fixes Required

## File: lib/services/meal_service.dart

### Fix 1: redeemMeal() - Line 40-67
**Change FROM:**
```dart
static Future<Map<String, dynamic>> redeemMeal({
  required String token,
  required String mealName,
  required String qrToken,
}) async {
  final response = await http.post(
    Uri.parse("$baseUrl/meals/redeem"),  // WRONG ENDPOINT
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
    body: jsonEncode({
      "mealName": mealName,  // WRONG FIELD NAME
      "qrToken": qrToken,    // WRONG FIELD NAME
    }),
  );
```

**Change TO:**
```dart
static Future<Map<String, dynamic>> redeemMeal({
  required String token,
  required String qrCode,
  required String mealType,
}) async {
  final response = await http.post(
    Uri.parse("$baseUrl/redemptions"),  // CORRECT ENDPOINT
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
    body: jsonEncode({
      "qrCode": qrCode,        // CORRECT FIELD NAME
      "mealType": mealType,    // CORRECT FIELD NAME
    }),
  );
```

---

### Fix 2: generateMealQR() - Line 77-118
**Change FROM:**
```dart
static Future<Map<String, dynamic>> generateMealQR({
  required String token,
  required String mealName,
  required String sessionDate,
}) async {
  final response = await http.post(
    Uri.parse("$baseUrl/meals/start-session"),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
    body: jsonEncode({
      "meal": mealName,           // WRONG FIELD NAME
      "sessionDate": sessionDate, // NOT USED BY BACKEND
    }),
  );

  final data = jsonDecode(response.body);

  if (response.statusCode == 200 || response.statusCode == 201) {
    final session = data["data"] ?? {};  // WRONG STRUCTURE
    final returnedDate = session["sessionDate"] ?? sessionDate;

    return {
      "success": true,
      "data": {
        "mealSession": {
          "sessionId": session["sessionId"],       // BACKEND RETURNS "_id"
          "mealName": session["meal"] ?? mealName, // BACKEND RETURNS "mealType"
          "qrToken": session["sessionToken"],      // BACKEND RETURNS "qrCode"
          "sessionDate": returnedDate,
          "day": _dayNameFrom(returnedDate),
        },
      },
    };
  }
```

**Change TO:**
```dart
static Future<Map<String, dynamic>> generateMealQR({
  required String token,
  required String mealType,
}) async {
  final response = await http.post(
    Uri.parse("$baseUrl/meals/start-session"),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
    body: jsonEncode({
      "mealType": mealType,  // CORRECT FIELD NAME
    }),
  );

  final data = jsonDecode(response.body);

  if (response.statusCode == 200 || response.statusCode == 201) {
    final session = data["session"] ?? {};  // CORRECT STRUCTURE
    
    return {
      "success": true,
      "data": {
        "mealSession": {
          "sessionId": session["_id"],        // CORRECT: backend returns "_id"
          "mealName": session["mealType"],    // CORRECT: backend returns "mealType"
          "qrToken": session["qrCode"],       // CORRECT: backend returns "qrCode"
          "sessionDate": session["date"],
          "day": _dayNameFrom(session["date"]),
        },
      },
    };
  }
```

---

### Fix 3: getCurrentMeal() - Line 120-140
**REMOVE or update to:**
```dart
// NOT USED BY BACKEND - this endpoint doesn't exist
// Use getMealSession(sessionId) instead
```

---

### Fix 4: endMealSession() - Line 142-169
**Change TO:**
```dart
static Future<Map<String, dynamic>> endMealSession({
  required String token,
  required String sessionId,
}) async {
  final response = await http.post(
    Uri.parse("$baseUrl/meals/end-session/$sessionId"),  // CORRECT: uses sessionId in URL
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
  );

  final data = jsonDecode(response.body);

  if (response.statusCode == 200) {
    return {"success": true, "data": data};
  }

  return {
    "success": false,
    "message": data["message"] ?? "Something went wrong",
  };
}
```

---

### Fix 5: getAdminOverview() - Line 189-202
**Change FROM:**
```dart
Uri.parse('$baseUrl/meals/admin-overview')  // ENDPOINT DOESN'T EXIST
```

**Change TO:**
```dart
Uri.parse('$baseUrl/admin/stats')  // CORRECT ENDPOINT
```

---

### Fix 6: getRecentRedemptions() - Line 207-221
**Change FROM:**
```dart
Uri.parse("$baseUrl/admin/redemptions?date=$date")  // ENDPOINT DOESN'T EXIST
```

**Change TO:**
```dart
Uri.parse("$baseUrl/reports/daily?date=$date")  // CORRECT ENDPOINT
```

---

### Fix 7: Remove getMealHistory() - Not needed
Line 171-187 - This endpoint exists but may not be called

---

### Fix 8: Remove getAdminMealHistory() - Not needed
Line 223-236 - This endpoint exists but may not be called

---

## File: lib/services/api_service_new.dart

### Fix: UserModel.fromJson() - Line 112-116
**Change FROM:**
```dart
factory UserModel.fromJson(Map<String, dynamic> j) =>
  UserModel(id: j['_id'] ?? '', name: j['name'] ?? '', email: j['email'] ?? '', role: j['role'] ?? 'student');
```

**Change TO:**
```dart
factory UserModel.fromJson(Map<String, dynamic> j) =>
  UserModel(id: j['_id'] ?? '', name: j['fullName'] ?? '', email: j['email'] ?? '', role: j['role'] ?? 'student');
  // Backend returns "fullName", not "name"
```

---

## File: backend/src/models/Redemption.js

### Fix: Standardize meal types to UPPERCASE ONLY
**Change FROM:**
```javascript
mealType: {
  type: String,
  enum: ['BREAKFAST', 'breakfast', 'LUNCH', 'lunch', 'SNACKS', 'snacks', 'DINNER', 'dinner'],
  required: true
},
```

**Change TO:**
```javascript
mealType: {
  type: String,
  enum: ['BREAKFAST', 'LUNCH', 'SNACKS', 'DINNER'],
  required: true
},
```

---

## File: backend/src/controllers/mealSessionController.js

### Fix: Return response structure that frontend expects
**Ensure responses return:**
```javascript
{
  success: true,
  session: {
    _id: "...",              // Frontend expects this as "sessionId"
    mealType: "LUNCH",       // Frontend expects this as "mealName"
    qrCode: "MEAL_...",      // Frontend expects this as "qrToken"
    date: "...",             // Frontend expects this as "sessionDate"
    startTime: "...",
    endTime: "...",
    isActive: true
  }
}
```

---

## Priority Order to Fix:

1. **CRITICAL (do first):**
   - [ ] Fix meal_service.dart redeemMeal()
   - [ ] Fix meal_service.dart generateMealQR()
   - [ ] Fix api_service_new.dart UserModel.fromJson()
   - [ ] Fix meal_service.dart getAdminOverview()
   - [ ] Fix meal_service.dart getRecentRedemptions()

2. **HIGH (do next):**
   - [ ] Fix meal_service.dart endMealSession()
   - [ ] Remove getCurrentMeal() and getAdminMealHistory()
   - [ ] Backend: Standardize meal types to UPPERCASE

3. **MEDIUM (after critical works):**
   - [ ] Test all flows end-to-end
   - [ ] Fix any remaining response format mismatches
   - [ ] Update error messages

---

## Testing After Fixes:

1. Login - check fullName displays
2. Start meal session - check QR code generates
3. Redeem meal - check tokens deducted
4. Admin stats - check overview displays
5. Booking - verify dates work correctly
