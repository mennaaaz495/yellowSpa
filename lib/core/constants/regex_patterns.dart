/// Centralized regex patterns used across the app
class RegexPatterns {
  static const String email = r'^[a-zA-Z0-9]+([._]?[a-zA-Z0-9]+)*@[a-zA-Z0-9]+(-?[a-zA-Z]+)*(\.[a-zA-Z]{2,})+$';

  static const String phone = r'''^(\+)?[0-9]{10,15}$''';

  static const String name = r'''^[a-zA-Z\u0600-\u06FF\s]{2,50}$''';

  static const String password =
      r'''^(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9])[a-zA-Z0-9@$!%*?&]{6,}$''';
}
