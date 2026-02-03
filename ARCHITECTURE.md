# 📱 Yellow Spa - Architecture & Validation Guide

## 🎯 مقدمة سريعة
تم تحويل المشروع من هيكل عشوائي إلى **Clean Architecture** احترافي يتبع أفضل الممارسات في Flutter.

---

## 📁 البنية الجديدة

```
lib/
├── core/                          # ❤️ قلب التطبيق
│   ├── constants/
│   │   └── app_constants.dart     # 📌 جميع الثوابت + Regex patterns
│   ├── validators/
│   │   └── app_validators.dart    # ✅ فالديشن مركزي لكل الحقول
│   ├── exceptions/
│   │   └── app_exceptions.dart    # ⚠️ Custom Exceptions
│   └── extensions/
│       └── string_extensions.dart # 🔧 Helper methods
│
├── models/                        # 📊 Data Models (Eloquent-like)
│   ├── app_user.dart
│   ├── appointment.dart
│   ├── service.dart
│   ├── staff.dart
│   └── review.dart
│
├── providers/                     # 🎮 State Management (Controllers)
│   ├── auth_provider.dart         # المصادقة
│   ├── services_provider.dart     # الخدمات
│   ├── staff_provider.dart        # الموظفين
│   ├── appointments_provider.dart # المواعيد
│   └── reviews_provider.dart      # التقييمات
│
├── services/                      # 🔌 Backend Logic (Repository Pattern)
│   ├── auth_service.dart          # Firebase Auth
│   ├── firestore_service.dart     # Database Operations
│   └── cloudinary_service.dart    # Image Upload
│
├── screens/                       # 🎨 UI (Views)
│   ├── auth/
│   ├── customer/
│   └── admin/
│
├── utils/                         # 🎨 UI Theme & Constants
│   └── app_theme.dart
│
└── main.dart                      # 🚀 Entry Point
```

---

## 🔄 Flow Architecture (Laravel-like مقابلة)

```
┌─────────────────────────────────────────────────────────────┐
│                      UI LAYER (Screens)                     │
│                   textformfield + buttons                   │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ↓ يستدعي
┌─────────────────────────────────────────────────────────────┐
│             PROVIDER LAYER (State Management)               │
│         AuthProvider, ServicesProvider, etc.               │
│    • Holds state (_isLoading, _error)                      │
│    • Calls Service layer                                   │
│    • Notifies UI of changes                                │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ↓ يستدعي
┌─────────────────────────────────────────────────────────────┐
│             SERVICE LAYER (Business Logic)                  │
│    AuthService, FirestoreService, CloudinaryService        │
│    • Validates data using AppValidators                    │
│    • Calls Firebase/API                                    │
│    • Throws Custom Exceptions                              │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ↓ يستدعي
┌─────────────────────────────────────────────────────────────┐
│           CORE LAYER (Utilities & Validation)              │
│    • AppValidators (Email, Password, Phone, etc.)          │
│    • AppConstants (Regex patterns, Firebase collections)   │
│    • Custom Exceptions (AppException, ValidationException) │
└─────────────────────────────────────────────────────────────┘
```

---

## 📝 مثال عملي: سجل دخول محترف

### 1️⃣ في الـ Screen (login_screen.dart)

```dart
TextFormField(
  controller: _emailController,
  validator: AppValidators.validateEmail,  // ✅ تحقق مركزي
  decoration: const InputDecoration(
    labelText: 'Email',
    prefixIcon: Icon(Icons.email),
  ),
)
```

### 2️⃣ عند الضغط على Login

```dart
Future<void> _handleLogin() async {
  if (!_formKey.currentState!.validate()) return; // ✅ Validation
  
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  
  try {
    final success = await authProvider.signIn(email, password);
    // Navigate based on role
  } catch (e) {
    // Handle error with custom exception
    if (e is ValidationException) {
      showSnackBar(e.message);
    }
  }
}
```

### 3️⃣ في AuthProvider

```dart
Future<bool> signIn(String email, String password) async {
  _isLoading = true;
  notifyListeners();
  
  try {
    _currentUser = await _authService.signInWithEmailAndPassword(
      email,
      password,
    );
    return _currentUser != null;
  } catch (e) {
    rethrow;  // ورمي الخطأ إلى الـ UI
  }
}
```

### 4️⃣ في AuthService (التحقق النهائي)

```dart
Future<AppUser?> signInWithEmailAndPassword(
  String email,
  String password,
) async {
  // ✅ التحقق من البيانات
  final emailValidation = AppValidators.validateEmail(email);
  if (emailValidation != null) {
    throw ValidationException('email', emailValidation);
  }
  
  // 🔥 استدعاء Firebase
  final credential = await _auth!.signInWithEmailAndPassword(
    email: email.trim(),
    password: password,
  );
  
  // 📝 جلب بيانات المستخدم
  return await getUserData(credential.user!.uid);
}
```

---

## ✅ جميع الـ Validators المتاحة

### 📧 Email Validation
```dart
AppValidators.validateEmail(email);
// ✅ يتحقق من:
// - مش فارغ
// - صيغة email صحيحة (regex)
// - طول معقول
```

### 🔐 Password Validation
```dart
AppValidators.validatePassword(password);
// ✅ يتحقق من:
// - 6 أحرف على الأقل
// - حرف كبير على الأقل
// - حرف صغير على الأقل
// - رقم على الأقل
```

### 👤 Name Validation
```dart
AppValidators.validateName(name);
// ✅ يتحقق من:
// - 2-50 حرف
// - حروف فقط (عربي + إنجليزي)
```

### 📱 Phone Validation
```dart
AppValidators.validatePhone(phone);
// ✅ يتحقق من:
// - 10-15 رقم
// - مع اختياري +
```

### 🎯 General Validators
```dart
AppValidators.validateRequired(value, fieldName: 'Name');
AppValidators.validatePrice(price);
AppValidators.validateServiceName(name);
AppValidators.validateDescription(description);
AppValidators.validateNotes(notes);
AppValidators.validateComment(comment);
AppValidators.validateRating(rating);
AppValidators.validatePasswordMatch(password, confirmPassword);
```

---

## 🎯 أين تعدّل الـ Validation؟

### الحالة 1️⃣: تريد تغيير regex الـ Email
```dart
📁 lib/core/constants/app_constants.dart

static const String emailPattern =
    r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+$';
```

### الحالة 2️⃣: تريد تغيير رسالة خطأ
```dart
📁 lib/core/validators/app_validators.dart

static String? validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return 'Email is required';  // ← عدّل هنا
  }
  // ...
}
```

### الحالة 3️⃣: تريد إضافة Validator جديد
```dart
📁 lib/core/validators/app_validators.dart

// أضف دالة جديدة:
static String? validateCustomField(String? value) {
  if (value == null || value.isEmpty) {
    return 'This field is required';
  }
  // Your custom validation logic
  return null;
}

// ثم استخدمها في الـ TextFormField:
TextFormField(
  validator: AppValidators.validateCustomField,
)
```

### الحالة 4️⃣: تريد فهم Exception System
```dart
📁 lib/core/exceptions/app_exceptions.dart

// الـ Exceptions المتاحة:
- ValidationException      // خطأ في البيانات المدخلة
- AuthException           // خطأ في المصادقة
- FirebaseException       // خطأ في Firebase
- NetworkException        // خطأ في الشبكة
- NotFoundException       // بيانات غير موجودة
- PermissionException     // لا توجد صلاحيات
- ServerException         // خطأ في الخادم

// الاستخدام:
try {
  await authService.signIn(email, password);
} on ValidationException catch (e) {
  showSnackBar(e.message);  // "Email is not valid"
} on AuthException catch (e) {
  showSnackBar(e.message);  // "Wrong password"
} on AppException catch (e) {
  showSnackBar(e.message);  // Generic message
}
```

---

## 🚀 كيف تستخدم Providers في الـ UI؟

### Approach 1: Consumer (لقراءة البيانات)
```dart
Consumer<AuthProvider>(
  builder: (context, authProvider, _) {
    if (authProvider.isLoading) {
      return CircularProgressIndicator();
    }
    return Text(authProvider.currentUser?.name ?? 'Not logged in');
  },
)
```

### Approach 2: Provider.of (للـ Methods)
```dart
Future<void> _handleLogin() async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  
  try {
    await authProvider.signIn(email, password);
  } catch (e) {
    // Handle error
  }
}
```

### Approach 3: Stream + StreamBuilder (للبيانات الحية)
```dart
StreamBuilder<List<Service>>(
  stream: Provider.of<ServicesProvider>(context).getServicesStream(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      return ListView.builder(
        itemCount: snapshot.data!.length,
        itemBuilder: (context, index) {
          return ServiceTile(service: snapshot.data![index]);
        },
      );
    }
    return CircularProgressIndicator();
  },
)
```

---

## 📊 ملخص سريع

| الـ Layer | المسؤولية | مثال |
|----------|---------|------|
| **Screens** | UI فقط، عرض البيانات | LoginScreen, HomeScreen |
| **Providers** | State Management، تحديث UI | AuthProvider, ServicesProvider |
| **Services** | Business Logic، API Calls | AuthService, FirestoreService |
| **Core/Validators** | Validation Rules | AppValidators.validateEmail |
| **Core/Exceptions** | Error Handling | ValidationException, AuthException |
| **Core/Constants** | Regex, Collections, Messages | AppConstants.emailPattern |

---

## 💡 Pro Tips

1. ✅ **هل تحتاج input validation؟**
   → استخدم `AppValidators.validateXXX()`

2. ✅ **هل تريد رسالة خطأ custom؟**
   → استخدم `AppException` subclasses

3. ✅ **هل تريد constants أو regex؟**
   → اذهب إلى `AppConstants`

4. ✅ **هل تريد إضافة feature جديد؟**
   → اتبع نفس الـ pattern (Model → Service → Provider → Screen)

5. ✅ **لو حصل خطأ في validation؟**
   → تحقق من `lib/core/validators/app_validators.dart`

---

## 🎓 الخلاصة

```
أنت الآن معك professional structure:

✅ Validation مركزي وقابل للتعديل
✅ Exception Handling احترافي
✅ State Management منظم (Provider)
✅ Clean Architecture (Core → Service → Provider → UI)
✅ Easy to maintain and scale
✅ Production-ready code
```

**Happy Coding! 🚀💪**
