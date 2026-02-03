import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/membership.dart';
import '../../models/membership_purchase.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';

class CustomerMembershipsScreen extends StatefulWidget {
  const CustomerMembershipsScreen({super.key});

  @override
  State<CustomerMembershipsScreen> createState() =>
      _CustomerMembershipsScreenState();
}

class _CustomerMembershipsScreenState extends State<CustomerMembershipsScreen> {
  final _firestoreService = FirestoreService();
  final _currency = NumberFormat.simpleCurrency();

  int _step = 0;
  Membership? _selectedMembership;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Memberships'),
        backgroundColor: AppTheme.primaryOliveGreen,
      ),
      backgroundColor: AppTheme.cream,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Step ${_step + 1} of 3',
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.darkOliveGreen,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _step == 0
                  ? 'Select a membership'
                  : _step == 1
                      ? 'Review details'
                      : 'Review and checkout',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkOliveGreen,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _buildStepContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return _buildSelectStep();
      case 1:
        return _buildReviewDetailsStep();
      case 2:
        return _buildCheckoutStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSelectStep() {
    return StreamBuilder<List<Membership>>(
      stream: _firestoreService.getMemberships(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final memberships = snapshot.data ?? [];
        if (memberships.isEmpty) {
          return const Center(
            child: Text(
              'No memberships available yet.',
              style: TextStyle(color: AppTheme.darkOliveGreen),
            ),
          );
        }
        return ListView.builder(
          itemCount: memberships.length,
          itemBuilder: (context, index) {
            final m = memberships[index];
            final isSelected = _selectedMembership?.id == m.id;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedMembership = m;
                  _step = 1;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFA726), Color(0xFFFF7043)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                  border: isSelected
                      ? Border.all(color: Colors.white, width: 2)
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '1 month membership',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          _currency.format(m.price),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      m.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${m.sessionsCount} sessions',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Redeem on 1 service',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildReviewDetailsStep() {
    final m = _selectedMembership;
    if (m == null) {
      return const Center(
        child: Text('Please select a membership first.'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFFFFA726), Color(0xFFFF7043)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Membership price  ${_currency.format(m.price)}',
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
              const SizedBox(height: 16),
              const Text(
                'Sessions',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                '${m.sessionsCount} sessions',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '1 month membership\nRedeem on 1 service',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                _step = 2;
              });
            },
            child: const Text('Continue'),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckoutStep() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.currentUser;
    final m = _selectedMembership;

    if (user == null || m == null) {
      return const Center(
        child: Text('You need to be logged in to continue.'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Salon & Yellow Spa',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkOliveGreen,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  m.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.darkOliveGreen,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '1 month membership',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.lightOliveGreen,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.darkOliveGreen,
                      ),
                    ),
                    Text(
                      _currency.format(m.price),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkOliveGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Important info from Yellow Spa\nOnline booking is available only for in-salon services.',
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.darkOliveGreen,
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              // TODO: integrate payment gateway here.
              final purchase = MembershipPurchase(
                id: _firestoreService.generateId(),
                userId: user.id,
                userName: user.name,
                userEmail: user.email,
                membershipId: m.id,
                membershipName: m.name,
                price: m.price,
                status: MembershipPurchaseStatus.pending,
                createdAt: DateTime.now(),
              );

              try {
                await _firestoreService.addMembershipPurchase(purchase);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Membership created. Redirecting to payment...'),
                    backgroundColor: AppTheme.successGreen,
                  ),
                );
                // You can now navigate to your external payment flow.
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to start membership payment: $e'),
                    backgroundColor: AppTheme.errorRed,
                  ),
                );
              }
            },
            child: const Text('Pay now'),
          ),
        ),
      ],
    );
  }
}

