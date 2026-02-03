import 'firebase_constants.dart';
import 'validation_constants.dart';
import 'app_messages.dart';
import 'app_config.dart';

class AppConstants {
  // Firebase collections
  static const String usersCollection = FirebaseConstants.usersCollection;
  static const String servicesCollection = FirebaseConstants.servicesCollection;
  static const String staffCollection = FirebaseConstants.staffCollection;
  static const String appointmentsCollection = FirebaseConstants.appointmentsCollection;
  static const String membershipsCollection = FirebaseConstants.membershipsCollection;
  static const String reviewsCollection = FirebaseConstants.reviewsCollection;
  static const String membershipPurchasesCollection = FirebaseConstants.membershipPurchasesCollection;
  static const String giftCardPurchasesCollection = FirebaseConstants.giftCardPurchasesCollection;

  // Storage paths
  static const String serviceImagesPath = FirebaseConstants.serviceImagesPath;
  static const String staffImagesPath = FirebaseConstants.staffImagesPath;

  // Validation constraints
  static const int minPasswordLength = ValidationConstants.minPasswordLength;
  static const int maxPasswordLength = ValidationConstants.maxPasswordLength;
  static const int maxNameLength = ValidationConstants.maxNameLength;
  static const int minNameLength = ValidationConstants.minNameLength;
  static const int maxPhoneLength = ValidationConstants.maxPhoneLength;
  static const int minPhoneLength = ValidationConstants.minPhoneLength;

  // Business config
  static List<String> get timeSlots => AppConfig.timeSlots;

  // Messages
  static const String firebaseNotInitialized = AppMessages.firebaseNotInitialized;
  static const String unknownError = AppMessages.unknownError;
  static const String networkError = AppMessages.networkError;
  static const String validationError = AppMessages.validationError;

  static const String operationSuccess = AppMessages.operationSuccess;
  static const String loginSuccess = AppMessages.loginSuccess;
  static const String registrationSuccess = AppMessages.registrationSuccess;
  static const String logoutSuccess = AppMessages.logoutSuccess;
}
