import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/appointment.dart';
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
                        children: [
                          Expanded(
                            child: Text(
                              appointment.serviceName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryOliveGreen,
                              ),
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
}
