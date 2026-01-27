import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service.dart';
import '../models/staff.dart';
import '../models/appointment.dart';
import '../models/review.dart';
import '../utils/constants.dart';
import 'package:uuid/uuid.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  // Services
  Future<void> addService(Service service) async {
    try {
      await _firestore
          .collection(AppConstants.servicesCollection)
          .doc(service.id)
          .set(service.toMap());
    } catch (e) {
      throw Exception('Failed to add service: $e');
    }
  }

  Future<void> updateService(Service service) async {
    try {
      await _firestore
          .collection(AppConstants.servicesCollection)
          .doc(service.id)
          .update(service.toMap());
    } catch (e) {
      throw Exception('Failed to update service: $e');
    }
  }

  Future<void> deleteService(String serviceId) async {
    try {
      await _firestore
          .collection(AppConstants.servicesCollection)
          .doc(serviceId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete service: $e');
    }
  }

  Stream<List<Service>> getServices() {
    return _firestore
        .collection(AppConstants.servicesCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Service.fromMap(doc.data()))
            .toList());
  }

  // Staff
  Future<void> addStaff(Staff staff) async {
    try {
      await _firestore
          .collection(AppConstants.staffCollection)
          .doc(staff.id)
          .set(staff.toMap());
    } catch (e) {
      throw Exception('Failed to add staff: $e');
    }
  }

  Future<void> updateStaff(Staff staff) async {
    try {
      await _firestore
          .collection(AppConstants.staffCollection)
          .doc(staff.id)
          .update(staff.toMap());
    } catch (e) {
      throw Exception('Failed to update staff: $e');
    }
  }

  Future<void> deleteStaff(String staffId) async {
    try {
      await _firestore
          .collection(AppConstants.staffCollection)
          .doc(staffId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete staff: $e');
    }
  }

  // Get all staff (for admin - includes inactive)
  Stream<List<Staff>> getAllStaff() {
    return _firestore
        .collection(AppConstants.staffCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Staff.fromMap(doc.data()))
            .toList());
  }

  // Get only active staff (for customers)
  Stream<List<Staff>> getStaff() {
    return _firestore
        .collection(AppConstants.staffCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Staff.fromMap(doc.data()))
            .toList());
  }

  // Appointments
  Future<void> addAppointment(Appointment appointment) async {
    try {
      await _firestore
          .collection(AppConstants.appointmentsCollection)
          .doc(appointment.id)
          .set(appointment.toMap());
    } catch (e) {
      throw Exception('Failed to book appointment: $e');
    }
  }

  Future<void> updateAppointment(Appointment appointment) async {
    try {
      await _firestore
          .collection(AppConstants.appointmentsCollection)
          .doc(appointment.id)
          .update(appointment.toMap());
    } catch (e) {
      throw Exception('Failed to update appointment: $e');
    }
  }

  Stream<List<Appointment>> getAppointments() {
    return _firestore
        .collection(AppConstants.appointmentsCollection)
        .orderBy('appointmentDate', descending: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Appointment.fromMap(doc.data()))
            .toList());
  }

  Stream<List<Appointment>> getUserAppointments(String userId) {
    return _firestore
        .collection(AppConstants.appointmentsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('appointmentDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Appointment.fromMap(doc.data()))
            .toList());
  }

  String generateId() => _uuid.v4();

  // Reviews
  Future<void> addReview(Review review) async {
    try {
      await _firestore
          .collection(AppConstants.reviewsCollection)
          .doc(review.id)
          .set(review.toMap());
    } catch (e) {
      throw Exception('Failed to add review: $e');
    }
  }

  Stream<List<Review>> getStaffReviews(String staffId) {
    return _firestore
        .collection(AppConstants.reviewsCollection)
        .where('staffId', isEqualTo: staffId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Review.fromMap(doc.data()))
            .toList());
  }
}
