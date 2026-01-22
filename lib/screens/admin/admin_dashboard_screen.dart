import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/appointment.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final currency = NumberFormat.simpleCurrency();

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: StreamBuilder<List<Appointment>>(
          stream: firestoreService.getAppointments(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final appointments = snapshot.data ?? [];
            final now = DateTime.now();

            double totalRevenue = 0;
            double todayRevenue = 0;
            int totalAppointments = appointments.length;
            int pending = 0, confirmed = 0, completed = 0, cancelled = 0, upcoming = 0;
            final Map<String, int> serviceCounts = {};

            for (final appt in appointments) {
              final isToday = appt.appointmentDate.year == now.year &&
                  appt.appointmentDate.month == now.month &&
                  appt.appointmentDate.day == now.day;

              if (appt.status == AppointmentStatus.completed ||
                  appt.status == AppointmentStatus.confirmed) {
                totalRevenue += appt.totalPrice;
                if (isToday) todayRevenue += appt.totalPrice;
              }

              switch (appt.status) {
                case AppointmentStatus.pending:
                  pending++;
                  break;
                case AppointmentStatus.confirmed:
                  confirmed++;
                  break;
                case AppointmentStatus.completed:
                  completed++;
                  break;
                case AppointmentStatus.cancelled:
                  cancelled++;
                  break;
              }

              if (appt.status == AppointmentStatus.confirmed &&
                  appt.appointmentDate.isAfter(now.subtract(const Duration(days: 1)))) {
                upcoming++;
              }

              serviceCounts.update(appt.serviceName, (v) => v + 1, ifAbsent: () => 1);
            }

            final topServices = serviceCounts.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value));

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Admin Dashboard',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppTheme.darkOliveGreen,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _RevenueCards(
                      totalRevenue: currency.format(totalRevenue),
                      todayRevenue: currency.format(todayRevenue),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: _KpiGrid(
                      totalAppointments: totalAppointments,
                      pending: pending,
                      confirmed: confirmed,
                      completed: completed,
                      cancelled: cancelled,
                      upcoming: upcoming,
                    ),
                  ),
                ),
                if (topServices.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Top Services',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkOliveGreen,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...topServices.take(5).map(
                            (entry) => _TopServiceTile(
                              name: entry.key,
                              count: entry.value,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RevenueCards extends StatelessWidget {
  final String totalRevenue;
  final String todayRevenue;
  const _RevenueCards({required this.totalRevenue, required this.todayRevenue});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Total Revenue',
            value: totalRevenue,
            icon: Icons.payments,
            color: AppTheme.primaryOliveGreen,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Today',
            value: todayRevenue,
            icon: Icons.calendar_today,
            color: AppTheme.lightOliveGreen,
          ),
        ),
      ],
    );
  }
}

class _KpiGrid extends StatelessWidget {
  final int totalAppointments;
  final int pending;
  final int confirmed;
  final int completed;
  final int cancelled;
  final int upcoming;
  const _KpiGrid({
    required this.totalAppointments,
    required this.pending,
    required this.confirmed,
    required this.completed,
    required this.cancelled,
    required this.upcoming,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _StatCard(
          title: 'Total Appointments',
          value: '$totalAppointments',
          icon: Icons.event_available,
          color: AppTheme.primaryOliveGreen,
        ),
        _StatCard(
          title: 'Upcoming',
          value: '$upcoming',
          icon: Icons.schedule,
          color: AppTheme.lightOliveGreen,
        ),
        _StatCard(
          title: 'Pending',
          value: '$pending',
          icon: Icons.hourglass_bottom,
          color: Colors.orange.shade400,
        ),
        _StatCard(
          title: 'Confirmed',
          value: '$confirmed',
          icon: Icons.check_circle,
          color: AppTheme.successGreen,
        ),
        _StatCard(
          title: 'Completed',
          value: '$completed',
          icon: Icons.verified,
          color: Colors.teal.shade400,
        ),
        _StatCard(
          title: 'Cancelled',
          value: '$cancelled',
          icon: Icons.cancel,
          color: AppTheme.errorRed,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.darkOliveGreen,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkOliveGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopServiceTile extends StatelessWidget {
  final String name;
  final int count;
  const _TopServiceTile({required this.name, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.veryLightOlive),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.darkOliveGreen,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            children: [
              const Icon(Icons.bar_chart, size: 16, color: AppTheme.primaryOliveGreen),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryOliveGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
