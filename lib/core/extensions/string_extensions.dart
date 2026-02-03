import 'package:yellowspa/core/constants/regex_patterns.dart';

/// String extensions for useful utilities
extension StringExtensions on String {
  /// Check if email is valid
  bool get isValidEmail {
    final regExp = RegExp(RegexPatterns.email);
    return regExp.hasMatch(this);
  }

  /// Check if phone is valid
  bool get isValidPhone {
    final regExp = RegExp(RegexPatterns.phone);;
    return regExp.hasMatch(this);
  }

  /// Check if string is numeric
  bool get isNumeric {
    return double.tryParse(this) != null;
  }

  /// Check if string is empty or whitespace
  bool get isBlank {
    return isEmpty || trim().isEmpty;
  }

  /// Get initials from name
  String getInitials() {
    final parts = trim().split(' ');
    return parts
        .map((part) => part.isNotEmpty ? part[0].toUpperCase() : '')
        .take(2)
        .join();
  }

  /// Capitalize first letter
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }

  /// Convert to title case
  String toTitleCase() {
    return split(' ')
        .map((word) =>
            word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
