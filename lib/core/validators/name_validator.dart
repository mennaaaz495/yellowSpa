import '../constants/regex_patterns.dart';
import '../constants/app_constants.dart';

String? validateName(String? value) {
  if (value == null || value.isEmpty) return 'Name is required';
  final v = value.trim();
  if (v.length < AppConstants.minNameLength) return 'Name must be at least ${AppConstants.minNameLength} characters';
  if (v.length > AppConstants.maxNameLength) return 'Name is too long';
  final regExp = RegExp(RegexPatterns.name);
  if (!regExp.hasMatch(v)) return 'Name can only contain letters and spaces';
  return null;
}
