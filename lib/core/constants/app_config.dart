class AppConfig {
  static List<String> get timeSlots {
    final slots = <String>[];
    for (int hour = 14; hour <= 19; hour++) {
      for (int minute = 0; minute < 60; minute += 15) {
        if (hour == 19 && minute > 45) break;
        final time = DateTime(2000, 1, 1, hour, minute);
        slots.add(_formatTime(time));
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
}
