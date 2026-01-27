class AppConstants {
  // Collections
  static const String usersCollection = 'users';
  static const String servicesCollection = 'services';
  static const String staffCollection = 'staff';
  static const String appointmentsCollection = 'appointments';
  static const String reviewsCollection = 'reviews';
  static const String membershipPurchasesCollection = 'membershipPurchases';
  static const String giftCardPurchasesCollection = 'giftCardPurchases';
  
  // Storage Paths
  static const String serviceImagesPath = 'services';
  static const String staffImagesPath = 'staff';
  
  // Time Slots - from 2:00 PM to 7:45 PM with 15-minute intervals
  static List<String> get timeSlots {
    final slots = <String>[];
    for (int hour = 14; hour <= 19; hour++) {
      for (int minute = 0; minute < 60; minute += 15) {
        if (hour == 19 && minute > 45) break; // Stop at 7:45 PM
        final time = DateTime(2000, 1, 1, hour, minute);
        final formatted = _formatTime(time);
        slots.add(formatted);
      }
    }
    return slots;
  }
  
  static String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMinute $period';
  }
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
}
