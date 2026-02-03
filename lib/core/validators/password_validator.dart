import '../constants/regex_patterns.dart';
import '../constants/app_constants.dart';

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Password is required';
  if (value.length < AppConstants.minPasswordLength) {
    return 'Password must be at least ${AppConstants.minPasswordLength} characters';
  }
  if (value.length > AppConstants.maxPasswordLength) return 'Password is too long';
  if (!RegExp(r'[A-Z]').hasMatch(value)) return 'Password must contain at least one uppercase letter';
  if (!RegExp(r'[a-z]').hasMatch(value)) return 'Password must contain at least one lowercase letter';
  if (!RegExp(r'[0-9]').hasMatch(value)) return 'Password must contain at least one digit';
  // optional: additional pattern check
  final pattern = RegExp(RegexPatterns.password);
  if (!pattern.hasMatch(value)) return 'Password does not meet complexity requirements';
  return null;
}

String? validatePasswordMatch(String? password, String? confirmPassword) {
  if (confirmPassword == null || confirmPassword.isEmpty) return 'Please confirm your password';
  if (password != confirmPassword) return 'Passwords do not match';
  return null;
}
