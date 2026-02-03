
String? validateRequired(String? value, {String fieldName = 'This field'}) {
  if (value == null || value.isEmpty) return '$fieldName is required';
  return null;
}

String? validatePrice(String? value) {
  if (value == null || value.isEmpty) return 'Price is required';
  final price = double.tryParse(value);
  if (price == null || price <= 0) return 'Please enter a valid price';
  return null;
}

String? validateServiceName(String? value) {
  if (value == null || value.isEmpty) return 'Service name is required';
  final v = value.trim();
  if (v.length < 2) return 'Service name must be at least 2 characters';
  if (v.length > 100) return 'Service name is too long';
  return null;
}

String? validateDescription(String? value) {
  if (value == null || value.isEmpty) return 'Description is required';
  final v = value.trim();
  if (v.length < 10) return 'Description must be at least 10 characters';
  if (v.length > 500) return 'Description is too long';
  return null;
}

String? validateNotes(String? value) {
  if (value == null || value.isEmpty) return null;
  final v = value.trim();
  if (v.length > 500) return 'Notes are too long';
  return null;
}

String? validateComment(String? value) {
  if (value == null || value.isEmpty) return null;
  final v = value.trim();
  if (v.length > 300) return 'Comment is too long';
  return null;
}

String? validateRating(int? value) {
  if (value == null || value < 1 || value > 5) return 'Please select a rating between 1 and 5';
  return null;
}
