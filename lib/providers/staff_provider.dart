import 'package:flutter/foundation.dart';
import '../models/staff.dart';
import '../services/firestore_service.dart';
import '../core/exceptions/app_exceptions.dart';

/// Provider لإدارة الموظفين (Staff)
/// مسؤول عن جلب وتحديث بيانات الموظفين
class StaffProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Staff> _staff = [];
  bool _isLoading = false;
  String? _error;

  List<Staff> get staff => _staff;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// جلب الموظفين النشطين (للعملاء)
  Stream<List<Staff>> getStaffStream() {
    return _firestoreService.getStaff();
  }

  /// جلب جميع الموظفين بما فيهم غير النشطين (للمسؤولين)
  Stream<List<Staff>> getAllStaffStream() {
    return _firestoreService.getAllStaff();
  }

  /// إضافة موظف جديد (للمسؤولين فقط)
  Future<void> addStaff(Staff staff) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestoreService.addStaff(staff);
      _isLoading = false;
      notifyListeners();
    } on AppException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      rethrow;
    } catch (e) {
      _error = 'An unknown error occurred';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// تحديث بيانات موظف (للمسؤولين فقط)
  Future<void> updateStaff(Staff staff) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestoreService.updateStaff(staff);
      _isLoading = false;
      notifyListeners();
    } on AppException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      rethrow;
    } catch (e) {
      _error = 'An unknown error occurred';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// حذف موظف (للمسؤولين فقط)
  Future<void> deleteStaff(String staffId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestoreService.deleteStaff(staffId);
      _isLoading = false;
      notifyListeners();
    } on AppException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      rethrow;
    } catch (e) {
      _error = 'An unknown error occurred';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}
