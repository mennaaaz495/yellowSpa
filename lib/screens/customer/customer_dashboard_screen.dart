import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/service.dart';
import '../../models/staff.dart';
import '../../services/firestore_service.dart';
import 'customer_gift_card_screen.dart';
import 'customer_memberships_screen.dart';
import '../../utils/app_theme.dart';

class CustomerDashboardScreen extends StatelessWidget {
  const CustomerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final currency = NumberFormat.simpleCurrency();

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Hero header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: _HeroHeader(currency: currency),
              ),
            ),

            // Search bar and action chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _SearchAndActions(),
              ),
            ),

            // Top Services section title
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              sliver: SliverToBoxAdapter(
                child: _SectionTitle(title: 'Top Services'),
              ),
            ),

            // Top Services horizontal list
            SliverToBoxAdapter(
              child: SizedBox(
                height: 140,
                child: StreamBuilder<List<Service>>(
                  stream: firestoreService.getServices(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final services = snapshot.data ?? [];
                    if (services.isEmpty) {
                      return _EmptyState(icon: Icons.spa, message: 'No services yet');
                    }
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: services.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final service = services[index];
                        return _ServiceCard(service: service, currency: currency);
                      },
                    );
                  },
                ),
              ),
            ),

            // Best Specialists section title
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              sliver: SliverToBoxAdapter(
                child: _SectionTitle(title: 'Best Specialists'),
              ),
            ),

            // Best Specialists horizontal list
            SliverToBoxAdapter(
              child: SizedBox(
                height: 120,
                child: StreamBuilder<List<Staff>>(
                  stream: firestoreService.getStaff(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final staffList = snapshot.data ?? [];
                    if (staffList.isEmpty) {
                      return _EmptyState(icon: Icons.people, message: 'No staff yet');
                    }
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: staffList.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final staff = staffList[index];
                        return _StaffCard(staff: staff);
                      },
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 24),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------ HERO HEADER ------------------------
class _HeroHeader extends StatelessWidget {
  final NumberFormat currency;
  const _HeroHeader({required this.currency});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryOliveGreen, AppTheme.darkOliveGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white24,
                ),
                child: const Icon(Icons.spa, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome to Yellow Spa',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Text(
                      'Relax • Renew • Glow',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '20% OFF',
                  style: TextStyle(
                    color: AppTheme.primaryOliveGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CustomerMembershipsScreen(),
                      ),
                    );
                  },
                  child: const _MiniStat(
                    label: 'Memberships',
                    value: 'View',
                    icon: Icons.credit_card,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CustomerGiftCardScreen(),
                      ),
                    );
                  },
                  child: const _MiniStat(
                    label: 'Gift cards',
                    value: 'Buy',
                    icon: Icons.card_giftcard,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------ SEARCH & ACTIONS ------------------------
class _SearchAndActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        TextField(
          decoration: InputDecoration(
            hintText: 'Search services, specialists...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          textInputAction: TextInputAction.search,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              SizedBox(width: 4),
              _ActionChip(icon: Icons.spa, label: 'Spa'),
              _ActionChip(icon: Icons.face_retouching_natural, label: 'Facials'),
              _ActionChip(icon: Icons.brush, label: 'Makeup'),
              _ActionChip(icon: Icons.more_horiz, label: 'More'),
              SizedBox(width: 4),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ActionChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Chip(
        backgroundColor: AppTheme.veryLightOlive,
        label: Row(
          children: [
            Icon(icon, size: 16, color: AppTheme.primaryOliveGreen),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: AppTheme.darkOliveGreen)),
          ],
        ),
      ),
    );
  }
}

// ------------------------ SECTION TITLE ------------------------
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkOliveGreen,
            )),
      ],
    );
  }
}

// ------------------------ SERVICE CARD ------------------------
class _ServiceCard extends StatelessWidget {
  final Service service;
  final NumberFormat currency;
  const _ServiceCard({required this.service, required this.currency});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.spa, size: 32, color: AppTheme.primaryOliveGreen),
          const SizedBox(height: 8),
          Text(service.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppTheme.darkOliveGreen,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(service.description,
              style: const TextStyle(fontSize: 12, color: AppTheme.darkOliveGreen),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          const Spacer(),
          Text(currency.format(service.price),
              style: const TextStyle(
                color: AppTheme.primaryOliveGreen,
                fontWeight: FontWeight.bold,
              )),
        ],
      ),
    );
  }
}

// ------------------------ STAFF CARD ------------------------
class _StaffCard extends StatelessWidget {
  final Staff staff;
  const _StaffCard({required this.staff});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.person, size: 32, color: AppTheme.primaryOliveGreen),
          const SizedBox(height: 6),
          Text(staff.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.darkOliveGreen,
              )),
          const SizedBox(height: 2),
          Text(staff.role,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.primaryOliveGreen,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}

// ------------------------ MINI STATS ------------------------
class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _MiniStat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(radius: 16, backgroundColor: Colors.white.withOpacity(0.2), child: Icon(icon, color: Colors.white, size: 18)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      )),
                  const SizedBox(height: 2),
                  Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------ EMPTY STATE ------------------------
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 40, color: AppTheme.lightOliveGreen),
        const SizedBox(height: 8),
        Text(message, style: const TextStyle(color: AppTheme.darkOliveGreen)),
      ]),
    );
  }
}
