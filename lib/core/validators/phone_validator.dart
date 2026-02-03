import '../constants/regex_patterns.dart';
import '../constants/app_constants.dart';

String? validatePhone(String? value) {
  if (value == null || value.isEmpty) return 'Phone number is required';
  var v = value.replaceAll(' ', '').replaceAll('-', '');
  if (v.length < AppConstants.minPhoneLength) return 'Phone number is too short';
  if (v.length > AppConstants.maxPhoneLength) return 'Phone number is too long';
  final regExp = RegExp(RegexPatterns.phone);
  if (!regExp.hasMatch(v)) return 'Please enter a valid phone number';
  return null;
}
