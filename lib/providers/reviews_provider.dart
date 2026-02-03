import 'package:flutter/foundation.dart';
import '../models/review.dart';
import '../services/firestore_service.dart';
import '../core/validators/app_validators.dart';
import '../core/exceptions/app_exceptions.dart';

/// Provider لإدارة التقييمات (Reviews)
/// مسؤول عن إضافة وجلب التقييمات
class ReviewsProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _error;

  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// جلب تقييمات الموظف
  Stream<List<Review>> getStaffReviewsStream(String staffId) {
    return _firestoreService.getStaffReviews(staffId);
  }

  /// إضافة تقييم جديد
  Future<void> addReview(Review review) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Validate rating
      final ratingValidation = AppValidators.validateRating(review.rating);
      if (ratingValidation != null) {
        throw ValidationException('rating', ratingValidation);
      }

      // Validate comment if provided
      if (review.comment != null) {
        final commentValidation = AppValidators.validateComment(review.comment);
        if (commentValidation != null) {
          throw ValidationException('comment', commentValidation);
        }
      }

      await _firestoreService.addReview(review);
      _isLoading = false;
      notifyListeners();
    } on AppException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      rethrow;
    } catch (e) {
      _error = 'An unknown error occurred';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}
