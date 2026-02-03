import 'package:flutter/material.dart';
import '../../models/appointment.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';

class AdminAppointmentsScreen extends StatefulWidget {
  const AdminAppointmentsScreen({super.key});

  @override
  State<AdminAppointmentsScreen> createState() =>
      _AdminAppointmentsScreenState();
}

class _AdminAppointmentsScreenState extends State<AdminAppointmentsScreen> {
  static const int _pageSize = 20;
  int _visibleCount = _pageSize;
  final Set<String> _knownPaidVisaAppointments = {};

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final currencyFormatter =
        NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      body: StreamBuilder<List<Appointment>>(
        stream: firestoreService.getAppointments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          List<Appointment> appointments = snapshot.data ?? [];

          if (appointments.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today,
                      size: 64, color: AppTheme.lightOliveGreen),
                  SizedBox(height: 16),
                  Text(
                    'No appointments yet',
                    style: TextStyle(
                        fontSize: 18, color: AppTheme.lightOliveGreen),
                  ),
                ],
              ),
            );
          }

          // Always show newest first by createdAt
          appointments.sort(
            (a, b) => b.createdAt.compareTo(a.createdAt),
          );

          // Detect new paid online bookings (visa) and notify admin
          final newPaidVisa = appointments.where((a) =>
              a.paymentMethod == PaymentMethod.visa &&
              !_knownPaidVisaAppointments.contains(a.id));
          if (newPaidVisa.isNotEmpty) {
            for (final a in newPaidVisa) {
              _knownPaidVisaAppointments.add(a.id);
            }
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('New paid booking received'),
                  backgroundColor: AppTheme.successGreen,
                ),
              );
            });
          }

          final visible =
              appointments.take(_visibleCount.clamp(0, appointments.length)).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: visible.length + (visible.length < appointments.length ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= visible.length) {
                return Center(
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _visibleCount += _pageSize;
                      });
                    },
                    child: const Text('Load more'),
                  ),
                );
              }

              final appointment = visible[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Services + Status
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
                      _buildInfoRow(Icons.person, appointment.userName.trim()),
                      const SizedBox(height: 8),
                      _buildInfoRow(Icons.email, appointment.userEmail.trim()),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        Icons.calendar_today,
                        DateFormat('MMM dd, yyyy').format(appointment.appointmentDate),
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(Icons.access_time, appointment.timeSlot.trim()),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        Icons.attach_money,
                        currencyFormatter.format(appointment.totalPrice),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.payment,
                            size: 18,
                            color: AppTheme.darkOliveGreen,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Payment: ${appointment.paymentMethod.name.toUpperCase()}',
                            style: const TextStyle(color: AppTheme.darkOliveGreen),
                          ),
                        ],
                      ),
                      if (appointment.notes != null &&
                          appointment.notes!.trim().isNotEmpty) ...[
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
                              const Icon(
                                Icons.note,
                                size: 18,
                                color: AppTheme.darkOliveGreen,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  appointment.notes!.trim(),
                                  style: const TextStyle(color: AppTheme.darkOliveGreen),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      // Action Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (appointment.status == AppointmentStatus.pending) ...[
                            OutlinedButton(
                              onPressed: () => _updateStatus(
                                context,
                                appointment,
                                AppointmentStatus.confirmed,
                              ),
                              child: const Text('Confirm'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => _updateStatus(
                                context,
                                appointment,
                                AppointmentStatus.cancelled,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.errorRed,
                                side: const BorderSide(color: AppTheme.errorRed),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ] else if (appointment.status == AppointmentStatus.confirmed) ...[
                            OutlinedButton(
                              onPressed: () => _updateStatus(
                                context,
                                appointment,
                                AppointmentStatus.completed,
                              ),
                              child: const Text('Mark as completed'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => _updateStatus(
                                context,
                                appointment,
                                AppointmentStatus.cancelled,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.errorRed,
                                side: const BorderSide(color: AppTheme.errorRed),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ],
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
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppTheme.darkOliveGreen),
          ),
        ),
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

  Future<void> _updateStatus(
      BuildContext context,
      Appointment appointment,
      AppointmentStatus newStatus,
      ) async {
    final firestoreService = FirestoreService();
    try {
      await firestoreService.updateAppointment(
        appointment.copyWith(status: newStatus),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Appointment ${newStatus.name}'),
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
  }
}
