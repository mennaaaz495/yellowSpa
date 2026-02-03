/// Application messages (errors and success messages)
class AppMessages {
  // Errors
  static const String firebaseNotInitialized = 'Firebase is not initialized. Please configure Firebase.';
  static const String unknownError = 'An unknown error occurred';
  static const String networkError = 'Network error. Please try again later';
  static const String validationError = 'Validation error';

  // Success
  static const String operationSuccess = 'Operation completed successfully';
  static const String loginSuccess = 'Logged in successfully';
  static const String registrationSuccess = 'Registered successfully';
  static const String logoutSuccess = 'Logged out successfully';
}
