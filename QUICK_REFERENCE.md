# 🚀 Quick Reference - Yellow Spa Validation System

## 📍 خريطة سريعة

```
لو كنت تريد...              →  اذهب إلى...
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
1. تعديل رسالة validation  → lib/core/validators/app_validators.dart
2. تغيير regex email      → lib/core/constants/app_constants.dart
3. إضافة validator جديد    → lib/core/validators/app_validators.dart
4. تغيير طول password     → lib/core/constants/app_constants.dart
5. إضافة exception جديد   → lib/core/exceptions/app_exceptions.dart
6. استخدام في TextFormField → validator: AppValidators.validateXXX
```

---

## ✅ جميع الـ Validators المتاحة

### Email
```dart
TextFormField(
  validator: AppValidators.validateEmail,
)
// يتحقق: مش فارغ + صيغة صحيحة + طول معقول
```

### Password
```dart
TextFormField(
  validator: AppValidators.validatePassword,
)
// يتحقق: 6+ حرف + حرف كبير + حرف صغير + رقم
```

### Password Confirmation
```dart
TextFormField(
  validator: (value) => AppValidators.validatePasswordMatch(
    _passwordController.text,
    value,
  ),
)
// يتحقق: هل passwords متطابقة
```

### Name
```dart
TextFormField(
  validator: AppValidators.validateName,
)
// يتحقق: 2-50 حرف + حروف فقط (عربي/إنجليزي)
```

### Phone
```dart
TextFormField(
  validator: AppValidators.validatePhone,
)
// يتحقق: 10-15 رقم + اختياري +
```

### Required Field
```dart
TextFormField(
  validator: (value) =>
      AppValidators.validateRequired(value, fieldName: 'اسمك'),
)
// يتحقق: مش فارغ بس
```

### Price
```dart
TextFormField(
  validator: AppValidators.validatePrice,
)
// يتحقق: رقم صحيح > 0
```

### Service Name
```dart
TextFormField(
  validator: AppValidators.validateServiceName,
)
// يتحقق: 2+ حرف + أقل من 100
```

### Description
```dart
TextFormField(
  validator: AppValidators.validateDescription,
)
// يتحقق: 10-500 حرف
```

### Notes (Optional)
```dart
TextFormField(
  validator: AppValidators.validateNotes,
)
// يتحقق: أقل من 500 حرف (optional)
```

### Comment (Optional)
```dart
TextFormField(
  validator: AppValidators.validateComment,
)
// يتحقق: أقل من 300 حرف (optional)
```

### Rating
```dart
DropdownButton(
  value: _rating,
  onChanged: (value) {
    final error = AppValidators.validateRating(value);
    // يتحقق: 1-5 فقط
  },
)
```

---

## 🎯 Exception Handling Pattern

### في الـ Service Method:
```dart
Future<void> someMethod() async {
  try {
    // عملية ما
    await firestore.collection('users').add(data);
  } on ValidationException catch (e) {
    // خطأ في البيانات
    print(e.message); // "Email is not valid"
    rethrow;
  } on AuthException catch (e) {
    // خطأ في المصادقة
    print(e.message); // "Wrong password"
    rethrow;
  } on AppFirebaseException catch (e) {
    // خطأ في Firebase
    print(e.message); // Firebase error message
    rethrow;
  }
}
```

### في الـ Screen/Provider:
```dart
try {
  await authProvider.signIn(email, password);
} on ValidationException catch (e) {
  showSnackBar(e.message); // معروض للمستخدم
} on AuthException catch (e) {
  showSnackBar(e.message);
} on AppException catch (e) {
  showSnackBar(e.message);
}
```

---

## 📊 File Locations

```
lib/
├── core/                    ← كل شيء validation + exceptions
│   ├── constants/
│   │   └── app_constants.dart   (Regex, Collections, Constants)
│   ├── validators/
│   │   └── app_validators.dart  (جميع الـ validators)
│   ├── exceptions/
│   │   └── app_exceptions.dart  (جميع الـ exceptions)
│   └── extensions/
│       └── string_extensions.dart
│
├── providers/               ← State Management
│   ├── auth_provider.dart
│   ├── services_provider.dart
│   ├── staff_provider.dart
│   ├── appointments_provider.dart
│   └── reviews_provider.dart
│
├── services/               ← Business Logic
│   ├── auth_service.dart
│   └── firestore_service.dart
│
└── screens/                ← UI Layer
    ├── auth/
    ├── customer/
    └── admin/
```

---

## 🔍 أمثلة استخدام متقدمة

### مثال 1: Custom Validator
```dart
TextFormField(
  validator: (value) {
    final emailValidation = AppValidators.validateEmail(value);
    if (emailValidation != null) return emailValidation;
    
    // إضافة تحقق custom
    if (value!.endsWith('.com')) {
      return 'Only .org emails allowed';
    }
    return null;
  },
)
```

### مثال 2: Multiple Validators
```dart
String? validateUsername(String? value) {
  if (value == null || value.isEmpty) {
    return 'Username is required';
  }
  if (value.length < 3) {
    return 'Username must be at least 3 characters';
  }
  if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
    return 'Username can only contain letters, numbers, and underscores';
  }
  return null;
}

// استخدم في الـ validators file
TextFormField(
  validator: validateUsername,
)
```

### مثال 3: Dynamic Error Messages
```dart
Future<void> registerUser(String email) async {
  final validation = AppValidators.validateEmail(email);
  if (validation != null) {
    showSnackBar(validation); // "Email is required" أو "Invalid email"
    return;
  }
  // Continue with registration
}
```

---

## ⚡ Performance Tips

1. **استخدم Streams للـ lists**:
```dart
StreamBuilder<List<Service>>(
  stream: Provider.of<ServicesProvider>(context).getServicesStream(),
  builder: (context, snapshot) { /* ... */ },
)
```

2. **استخدم Consumer للـ updates**:
```dart
Consumer<AuthProvider>(
  builder: (context, authProvider, _) {
    if (authProvider.isLoading) {
      return CircularProgressIndicator();
    }
    return Text(authProvider.currentUser?.name ?? 'Guest');
  },
)
```

3. **استخدم Provider.of(listen: false) للـ methods**:
```dart
final authProvider = Provider.of<AuthProvider>(context, listen: false);
await authProvider.signIn(email, password);
```

---

## 🐛 Debugging Tips

### 1. Print Validation Result
```dart
String? result = AppValidators.validateEmail('test@email.com');
print('Validation result: $result'); // null = valid
```

### 2. Check Exception Type
```dart
try {
  await someMethod();
} catch (e) {
  print('Exception type: ${e.runtimeType}');
  print('Message: ${e.toString()}');
}
```

### 3. Enable Debug Prints
```dart
// في أي service method:
debugPrint('Email validation: ${AppValidators.validateEmail(email)}');
debugPrint('Starting Firebase call...');
```

---

## 🎓 Common Patterns

### Pattern 1: Form Validation
```dart
Future<void> _handleSubmit() async {
  if (!_formKey.currentState!.validate()) return; // مهم جداً!
  
  // proceed with API call
}
```

### Pattern 2: Error Handling
```dart
try {
  await provider.doSomething();
  showSnackBar('Success!');
} on AppException catch (e) {
  showSnackBar(e.message);
}
```

### Pattern 3: Loading State
```dart
Consumer<SomeProvider>(
  builder: (context, provider, _) {
    return provider.isLoading
        ? CircularProgressIndicator()
        : YourContent();
  },
)
```

---

## ✨ Checklist: Adding New Feature

```
□ 1. Add model class (lib/models/)
□ 2. Add service methods (lib/services/)
□ 3. Create provider (lib/providers/)
□ 4. Create/update validators (lib/core/validators/)
□ 5. Create screen (lib/screens/)
□ 6. Add validators to TextFormFields
□ 7. Add provider to main.dart
□ 8. Test validation messages
□ 9. Test exception handling
□ 10. Documentation
```

---

## 🚀 Resources

- **Architecture Guide**: [ARCHITECTURE.md](./ARCHITECTURE.md)
- **Validation Guide**: [VALIDATION_GUIDE.md](./VALIDATION_GUIDE.md)
- **This File**: [QUICK_REFERENCE.md](./QUICK_REFERENCE.md)

---

**Last Updated**: January 2026  
**Status**: Production Ready ✅  
**Version**: 1.0.0
