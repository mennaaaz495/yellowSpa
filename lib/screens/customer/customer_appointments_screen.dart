import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/appointment.dart';
import '../../models/review.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';

class CustomerAppointmentsScreen extends StatelessWidget {
  const CustomerAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.currentUser == null) {
      return const Center(
        child: Text('Please login to view appointments'),
      );
    }

    return Scaffold(
      body: StreamBuilder<List<Appointment>>(
        stream: firestoreService.getUserAppointments(authProvider.currentUser!.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final appointments = snapshot.data ?? [];

          if (appointments.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today, size: 64, color: AppTheme.lightOliveGreen),
                  SizedBox(height: 16),
                  Text(
                    'No appointments yet',
                    style: TextStyle(fontSize: 18, color: AppTheme.lightOliveGreen),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final appointment = appointments[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (appointment.services.length == 1)
                                  Text(
                                    appointment.services.first.serviceName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryOliveGreen,
                                    ),
                                  )
                                else ...[
                                  const Text(
                                    'Services:',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryOliveGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  ...appointment.services.map((s) => Padding(
                                    padding: const EdgeInsets.only(left: 8, bottom: 2),
                                    child: Row(
                                      children: [
                                        const Text('• ', style: TextStyle(color: AppTheme.darkOliveGreen)),
                                        Expanded(
                                          child: Text(
                                            '${s.serviceName} (\$${s.price.toStringAsFixed(2)})',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: AppTheme.darkOliveGreen,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                                ],
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(appointment.status),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              appointment.status.name.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(Icons.calendar_today, DateFormat('MMM dd, yyyy').format(appointment.appointmentDate)),
                      const SizedBox(height: 8),
                      _buildInfoRow(Icons.access_time, appointment.timeSlot),
                      const SizedBox(height: 8),
                      _buildInfoRow(Icons.attach_money, '\$${appointment.totalPrice.toStringAsFixed(2)}'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.payment, size: 18, color: AppTheme.darkOliveGreen),
                          const SizedBox(width: 8),
                          Text(
                            'Payment: ${appointment.paymentMethod.name.toUpperCase()}',
                            style: const TextStyle(color: AppTheme.darkOliveGreen),
                          ),
                        ],
                      ),
                      if (appointment.staffName != null) ...[
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.person, 'Staff: ${appointment.staffName!}'),
                      ],
                      if (appointment.staffRating != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 18, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              appointment.staffRating!.toStringAsFixed(1),
                              style: const TextStyle(
                                color: AppTheme.darkOliveGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.veryLightOlive,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.note, size: 18, color: AppTheme.darkOliveGreen),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  appointment.notes!,
                                  style: const TextStyle(color: AppTheme.darkOliveGreen),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      if (appointment.staffId != null &&
                          appointment.status == AppointmentStatus.completed &&
                          !appointment.hasReview)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => _showReviewDialog(context, appointment),
                            icon: const Icon(Icons.star_rate, color: AppTheme.primaryOliveGreen),
                            label: const Text('Rate staff'),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.darkOliveGreen),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: AppTheme.darkOliveGreen)),
      ],
    );
  }

  Color _getStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.orange;
      case AppointmentStatus.confirmed:
        return AppTheme.successGreen;
      case AppointmentStatus.completed:
        return AppTheme.primaryOliveGreen;
      case AppointmentStatus.cancelled:
        return AppTheme.errorRed;
    }
  }

  Future<void> _showReviewDialog(
    BuildContext context,
    Appointment appointment,
  ) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null || appointment.staffId == null) return;

    int selectedRating = 0;
    String comment = '';

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Rate your staff'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starIndex = index + 1;
                      final isSelected = starIndex <= selectedRating;
                      return IconButton(
                        icon: Icon(
                          isSelected ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                        ),
                        onPressed: () {
                          setState(() {
                            selectedRating = starIndex;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Write a review (optional)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => comment = value,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: selectedRating == 0
                      ? null
                      : () async {
                          final firestoreService = FirestoreService();
                          final review = Review(
                            id: firestoreService.generateId(),
                            appointmentId: appointment.id,
                            staffId: appointment.staffId!,
                            userId: user.id,
                            userName: user.name,
                            rating: selectedRating,
                            comment: comment.trim().isEmpty ? null : comment.trim(),
                            createdAt: DateTime.now(),
                          );

                          try {
                            await firestoreService.addReview(review);
                            await firestoreService.updateAppointment(
                              appointment.copyWith(
                                hasReview: true,
                                staffRating: selectedRating.toDouble(),
                              ),
                            );
                            // ignore: use_build_context_synchronously
                            Navigator.pop(context);
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Thank you for your review!'),
                                backgroundColor: AppTheme.successGreen,
                              ),
                            );
                          } catch (e) {
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to submit review: $e'),
                                backgroundColor: AppTheme.errorRed,
                              ),
                            );
                          }
                        },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
