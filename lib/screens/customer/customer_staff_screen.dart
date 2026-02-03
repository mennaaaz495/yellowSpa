import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/staff.dart';
import '../../services/firestore_service.dart';
import '../../models/review.dart';
import '../../utils/app_theme.dart';

class CustomerStaffScreen extends StatelessWidget {
  const CustomerStaffScreen({super.key});

  static const List<String> _daysOfWeek = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Our Specialists'),
        backgroundColor: AppTheme.primaryOliveGreen,
      ),
      backgroundColor: AppTheme.cream,
      body: StreamBuilder<List<Staff>>(
        stream: firestoreService.getAllStaff(), // <-- important: get all staff, not only active
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final staffList = snapshot.data ?? [];

          if (staffList.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people, size: 64, color: AppTheme.lightOliveGreen),
                  SizedBox(height: 16),
                  Text(
                    'No specialists available',
                    style: TextStyle(fontSize: 18, color: AppTheme.lightOliveGreen),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: staffList.length,
            itemBuilder: (context, index) {
              final staff = staffList[index];

              // Determine availability
              String availabilityText;
              Color availabilityColor;
              IconData availabilityIcon;

              if (staff.isActive) {
                availabilityText = 'Active Now';
                availabilityColor = AppTheme.successGreen;
                availabilityIcon = Icons.check_circle;
              } else {
                // Inactive staff
                if (staff.availableFromDay != null && staff.availableFromHour != null) {
                  availabilityText =
                  'Not Active – will be active from ${_daysOfWeek[staff.availableFromDay!]} at ${staff.availableFromHour}';
                } else {
                  availabilityText = 'Not Active – schedule not set';
                }
                availabilityColor = AppTheme.errorRed;
                availabilityIcon = Icons.block;
              }

              return StreamBuilder<List<Review>>(
                stream: firestoreService.getStaffReviews(staff.id),
                builder: (context, reviewSnapshot) {
                  final reviews = reviewSnapshot.data ?? [];
                  double averageRating = 0;
                  if (reviews.isNotEmpty) {
                    averageRating = reviews
                            .map((r) => r.rating)
                            .reduce((a, b) => a + b) /
                        reviews.length;
                  }

                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Staff Photo
                            staff.imageUrl != null
                            ? ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: CachedNetworkImage(
                            imageUrl: staff.imageUrl!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              width: 100,
                              height: 100,
                              decoration: const BoxDecoration(
                                color: AppTheme.veryLightOlive,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(child: CircularProgressIndicator()),
                            ),
                            errorWidget: (context, url, error) => Container(
                              width: 100,
                              height: 100,
                              decoration: const BoxDecoration(
                                color: AppTheme.veryLightOlive,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person,
                                size: 50,
                                color: AppTheme.primaryOliveGreen,
                              ),
                            ),
                          ),
                        )
                            : Container(
                          width: 100,
                          height: 100,
                          decoration: const BoxDecoration(
                            color: AppTheme.veryLightOlive,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 50,
                            color: AppTheme.primaryOliveGreen,
                          ),
                        ),
                            const SizedBox(width: 16),

                            // Staff Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    staff.name,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryOliveGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 6),

                                  // Role badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.lightOliveGreen.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      staff.role,
                                      style: const TextStyle(
                                        color: AppTheme.darkOliveGreen,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  // Availability row
                                  Row(
                                    children: [
                                      Icon(availabilityIcon, size: 16, color: availabilityColor),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          availabilityText,
                                          style: TextStyle(
                                            color: availabilityColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 6),

                                  // Rating row
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.star,
                                        size: 16,
                                        color: reviews.isNotEmpty ? Colors.amber : AppTheme.lightOliveGreen,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        reviews.isEmpty
                                            ? 'No ratings yet'
                                            : '${averageRating.toStringAsFixed(1)} (${reviews.length} review${reviews.length > 1 ? 's' : ''})',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppTheme.darkOliveGreen,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Optional bio
                                  if (staff.bio != null && staff.bio!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      staff.bio!,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppTheme.darkOliveGreen,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
