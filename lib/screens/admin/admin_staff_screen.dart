import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/staff.dart';
import '../../services/firestore_service.dart';
import '../../services/cloudinary_service.dart';
import '../../utils/app_theme.dart';
import 'admin_staff_form_screen.dart';

class AdminStaffScreen extends StatelessWidget {
  const AdminStaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final cloudinaryService = CloudinaryService(); // Cloudinary

    return Scaffold(
      body: StreamBuilder<List<Staff>>(
        stream: firestoreService.getAllStaff(),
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
                    'No staff members yet',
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
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: staff.imageUrl != null
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: CachedNetworkImage(
                      imageUrl: staff.imageUrl!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const SizedBox(
                        width: 60,
                        height: 60,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => const Icon(Icons.error),
                    ),
                  )
                      : Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: AppTheme.veryLightOlive,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      color: AppTheme.primaryOliveGreen,
                    ),
                  ),
                  title: Text(
                    staff.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        staff.role,
                        style: const TextStyle(
                          color: AppTheme.primaryOliveGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (staff.bio != null && staff.bio!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          staff.bio!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Active/Inactive Toggle
                      Switch(
                        value: staff.isActive,
                        onChanged: (value) async {
                          try {
                            final updatedStaff = staff.copyWith(isActive: value);
                            await firestoreService.updateStaff(updatedStaff);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(value ? 'Staff activated' : 'Staff deactivated'),
                                backgroundColor: AppTheme.successGreen,
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to update: $e'),
                                backgroundColor: AppTheme.errorRed,
                              ),
                            );
                          }
                        },
                        activeColor: AppTheme.primaryOliveGreen,
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AdminStaffFormScreen(staff: staff),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: AppTheme.errorRed),
                        onPressed: () => deleteStaff(context, staff, cloudinaryService, firestoreService),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AdminStaffFormScreen(),
            ),
          );
        },
        backgroundColor: AppTheme.primaryOliveGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Future<void> deleteStaff(BuildContext context, Staff staff, CloudinaryService cloudinaryService, FirestoreService firestoreService) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Staff'),
        content: Text('Are you sure you want to delete ${staff.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // حذف الصورة من Cloudinary يحتاج backend مع الـ API Secret
      // هنا هنطبع تحذير بس
      if (staff.imageUrl != null) {
        print('Delete image from Cloudinary: ${staff.imageUrl}');
        // لو عندك backend endpoint لحذف الصور، ابعتي الطلب هناك
      }

      await firestoreService.deleteStaff(staff.id);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Staff deleted'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete: $e'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }
}
