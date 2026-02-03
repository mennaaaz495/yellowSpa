import 'package:flutter/foundation.dart';
import '../models/service.dart';
import '../services/firestore_service.dart';
import '../core/exceptions/app_exceptions.dart';

/// Provider لإدارة الخدمات (Services)
/// مسؤول عن جلب وتحديث بيانات الخدمات
class ServicesProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Service> _services = [];
  bool _isLoading = false;
  String? _error;

  List<Service> get services => _services;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// جلب الخدمات (للعملاء)
  /// تجلب الخدمات النشطة فقط
  Stream<List<Service>> getServicesStream() {
    return _firestoreService.getServices();
  }

  /// إضافة خدمة جديدة (للمسؤولين فقط)
  Future<void> addService(Service service) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestoreService.addService(service);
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

  /// تحديث خدمة موجودة (للمسؤولين فقط)
  Future<void> updateService(Service service) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestoreService.updateService(service);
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

  /// حذف خدمة (للمسؤولين فقط)
  Future<void> deleteService(String serviceId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestoreService.deleteService(serviceId);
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
