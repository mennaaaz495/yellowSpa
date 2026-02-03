import 'package:flutter/foundation.dart';
import '../models/appointment.dart';
import '../services/firestore_service.dart';
import '../core/exceptions/app_exceptions.dart';

/// Provider لإدارة المواعيد (Appointments)
/// مسؤول عن حجز وإدارة المواعيد
class AppointmentsProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Appointment> _appointments = [];
  bool _isLoading = false;
  String? _error;

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// جلب جميع المواعيد (للمسؤولين)
  Stream<List<Appointment>> getAllAppointmentsStream() {
    return _firestoreService.getAppointments();
  }

  /// جلب مواعيد المستخدم (للعملاء)
  Stream<List<Appointment>> getUserAppointmentsStream(String userId) {
    return _firestoreService.getUserAppointments(userId);
  }

  /// حجز موعد جديد
  Future<void> bookAppointment(Appointment appointment) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Validate appointment data
      if (appointment.appointmentDate.isBefore(DateTime.now())) {
        throw ValidationException(
          'appointmentDate',
          'Appointment date must be in the future',
        );
      }

      await _firestoreService.addAppointment(appointment);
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

  /// تحديث موعد (لإلغاء أو تأكيد الموعد)
  Future<void> updateAppointment(Appointment appointment) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestoreService.updateAppointment(appointment);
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
