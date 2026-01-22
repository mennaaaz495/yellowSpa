class AppConstants {
  // Collections
  static const String usersCollection = 'users';
  static const String servicesCollection = 'services';
  static const String staffCollection = 'staff';
  static const String appointmentsCollection = 'appointments';
  
  // Storage Paths
  static const String serviceImagesPath = 'services';
  static const String staffImagesPath = 'staff';
  
  // Time Slots
  static const List<String> timeSlots = [
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '01:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
    '05:00 PM',
    '06:00 PM',
  ];
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
}
