import 'email_validator.dart' as _email;
import 'password_validator.dart' as _password;
import 'name_validator.dart' as _name;
import 'phone_validator.dart' as _phone;
import 'general_validators.dart' as _general;

/// AppValidators keeps the original API and delegates to specialized files.
class AppValidators {
  static String? validateEmail(String? v) => _email.validateEmail(v);
  static String? validatePassword(String? v) => _password.validatePassword(v);
  static String? validatePasswordMatch(String? p, String? c) => _password.validatePasswordMatch(p, c);
  static String? validateName(String? v) => _name.validateName(v);
  static String? validatePhone(String? v) => _phone.validatePhone(v);

  // General validators
  static String? validateRequired(String? v, {String fieldName = 'This field'}) => _general.validateRequired(v, fieldName: fieldName);
  static String? validatePrice(String? v) => _general.validatePrice(v);
  static String? validateServiceName(String? v) => _general.validateServiceName(v);
  static String? validateDescription(String? v) => _general.validateDescription(v);
  static String? validateNotes(String? v) => _general.validateNotes(v);
  static String? validateComment(String? v) => _general.validateComment(v);
  static String? validateRating(int? v) => _general.validateRating(v);
}
