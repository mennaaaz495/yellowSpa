import 'package:cloud_firestore/cloud_firestore.dart' as fb;
import '../models/service.dart';
import '../models/staff.dart';
import '../models/appointment.dart';
import '../models/review.dart';
import '../models/membership.dart';
import '../models/membership_purchase.dart';
import '../models/gift_card_purchase.dart';
import '../core/constants/app_constants.dart';
import '../core/exceptions/app_exceptions.dart';
import 'package:uuid/uuid.dart';

class FirestoreService {
  final fb.FirebaseFirestore _firestore = fb.FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  // Services
  Future<void> addService(Service service) async {
    try {
      await _firestore
          .collection(AppConstants.servicesCollection)
          .doc(service.id)
          .set(service.toMap());
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException('Failed to add service: ${e.message}');
    } catch (e) {
      throw AppFirebaseException('Failed to add service: ${e.toString()}');
    }
  }

  Future<void> updateService(Service service) async {
    try {
      await _firestore
          .collection(AppConstants.servicesCollection)
          .doc(service.id)
          .update(service.toMap());
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException('Failed to update service: ${e.message}');
    } catch (e) {
      throw AppFirebaseException('Failed to update service: ${e.toString()}');
    }
  }

  Future<void> deleteService(String serviceId) async {
    try {
      await _firestore
          .collection(AppConstants.servicesCollection)
          .doc(serviceId)
          .delete();
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException('Failed to delete service: ${e.message}');
    } catch (e) {
      throw AppFirebaseException('Failed to delete service: ${e.toString()}');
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
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException('Failed to add staff: ${e.message}');
    } catch (e) {
      throw AppFirebaseException('Failed to add staff: ${e.toString()}');
    }
  }

  Future<void> updateStaff(Staff staff) async {
    try {
      await _firestore
          .collection(AppConstants.staffCollection)
          .doc(staff.id)
          .update(staff.toMap());
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException('Failed to update staff: ${e.message}');
    } catch (e) {
      throw AppFirebaseException('Failed to update staff: ${e.toString()}');
    }
  }

  Future<void> deleteStaff(String staffId) async {
    try {
      await _firestore
          .collection(AppConstants.staffCollection)
          .doc(staffId)
          .delete();
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException('Failed to delete staff: ${e.message}');
    } catch (e) {
      throw AppFirebaseException('Failed to delete staff: ${e.toString()}');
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
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException('Failed to book appointment: ${e.message}');
    } catch (e) {
      throw AppFirebaseException('Failed to book appointment: ${e.toString()}');
    }
  }

  Future<void> updateAppointment(Appointment appointment) async {
    try {
      await _firestore
          .collection(AppConstants.appointmentsCollection)
          .doc(appointment.id)
          .update(appointment.toMap());
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException('Failed to update appointment: ${e.message}');
    } catch (e) {
      throw AppFirebaseException('Failed to update appointment: ${e.toString()}');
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
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException('Failed to add review: ${e.message}');
    } catch (e) {
      throw AppFirebaseException('Failed to add review: ${e.toString()}');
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

  // Memberships (products)
  Future<void> addMembership(Membership membership) async {
    try {
      await _firestore
          .collection(AppConstants.membershipsCollection)
          .doc(membership.id)
          .set(membership.toMap());
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException('Failed to add membership: ${e.message}');
    } catch (e) {
      throw AppFirebaseException('Failed to add membership: ${e.toString()}');
    }
  }

  Stream<List<Membership>> getMemberships() {
    return _firestore
        .collection(AppConstants.membershipsCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Membership.fromMap(doc.data()))
            .toList());
  }

  // Membership purchases (per user)
  Future<void> addMembershipPurchase(MembershipPurchase purchase) async {
    try {
      await _firestore
          .collection(AppConstants.membershipPurchasesCollection)
          .doc(purchase.id)
          .set(purchase.toMap());
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException(
          'Failed to add membership purchase: ${e.message}');
    } catch (e) {
      throw AppFirebaseException(
          'Failed to add membership purchase: ${e.toString()}');
    }
  }

  // Gift card purchases
  Future<void> addGiftCardPurchase(GiftCardPurchase purchase) async {
    try {
      await _firestore
          .collection(AppConstants.giftCardPurchasesCollection)
          .doc(purchase.id)
          .set(purchase.toMap());
    } on fb.FirebaseException catch (e) {
      throw AppFirebaseException(
          'Failed to add gift card purchase: ${e.message}');
    } catch (e) {
      throw AppFirebaseException(
          'Failed to add gift card purchase: ${e.toString()}');
    }
  }
}
