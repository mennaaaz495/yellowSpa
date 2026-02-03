import '../constants/regex_patterns.dart';

String? validateEmail(String? value) {
  if (value == null || value.isEmpty) return 'Email is required';
  final v = value.trim();
  if (v.length > 40) return 'Email is too long';
  final regExp = RegExp(RegexPatterns.email);
  if (!regExp.hasMatch(v)) return 'Please enter a valid email address';
  return null;
}
