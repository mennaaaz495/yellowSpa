import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/gift_card_purchase.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';

class CustomerGiftCardScreen extends StatefulWidget {
  const CustomerGiftCardScreen({super.key});

  @override
  State<CustomerGiftCardScreen> createState() =>
      _CustomerGiftCardScreenState();
}

class _CustomerGiftCardScreenState extends State<CustomerGiftCardScreen> {
  final _firestoreService = FirestoreService();
  final _currency = NumberFormat.simpleCurrency(name: 'SAR');

  final List<double> _amounts = [200, 250, 600, 1000];
  int _step = 0;

  double? _selectedAmount;
  GiftCardRecipientType _recipientType = GiftCardRecipientType.gift;
  String? _selectedStyleId;

  final _senderNameController = TextEditingController();
  final _recipientNameController = TextEditingController();
  final _recipientEmailController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _senderNameController.dispose();
    _recipientNameController.dispose();
    _recipientEmailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gift card'),
        backgroundColor: AppTheme.primaryOliveGreen,
      ),
      backgroundColor: AppTheme.cream,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Step ${_step + 1} of 4',
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.darkOliveGreen,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _step == 0
                  ? 'Choose amount'
                  : _step == 1
                      ? 'Select a recipient'
                      : _step == 2
                          ? 'Choose a style'
                          : 'Share gift card',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkOliveGreen,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildStepContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return _buildAmountStep();
      case 1:
        return _buildRecipientStep();
      case 2:
        return _buildStyleStep();
      case 3:
        return _buildShareStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildAmountStep() {
    return ListView.separated(
      itemCount: _amounts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final amount = _amounts[index];
        return OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            side: const BorderSide(color: AppTheme.lightOliveGreen),
            backgroundColor:
                _selectedAmount == amount ? AppTheme.veryLightOlive : null,
            alignment: Alignment.centerLeft,
          ),
          onPressed: () {
            setState(() {
              _selectedAmount = amount;
              _step = 1;
            });
          },
          child: Text(
            _currency.format(amount),
            style: const TextStyle(
              color: AppTheme.darkOliveGreen,
              fontSize: 16,
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecipientStep() {
    return Column(
      children: [
        _buildRecipientTile(
          title: 'Send as a gift',
          subtitle: 'Share with someone else',
          type: GiftCardRecipientType.gift,
        ),
        const SizedBox(height: 12),
        _buildRecipientTile(
          title: 'Add to my account',
          subtitle: 'To spend yourself',
          type: GiftCardRecipientType.self,
        ),
      ],
    );
  }

  Widget _buildRecipientTile({
    required String title,
    required String subtitle,
    required GiftCardRecipientType type,
  }) {
    final isSelected = _recipientType == type;
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppTheme.primaryOliveGreen : AppTheme.lightOliveGreen,
        ),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: () {
        setState(() {
          _recipientType = type;
          _step = 2;
        });
      },
    );
  }

  Widget _buildStyleStep() {
    final styles = [
      'festive1',
      'festive2',
      'love1',
      'love2',
      'wedding1',
      'birthday1',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Festive',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.darkOliveGreen,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: styles.map((id) {
            final isSelected = _selectedStyleId == id;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedStyleId = id;
                  _step = 3;
                });
              },
              child: Container(
                width: 120,
                height: 70,
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primaryOliveGreen : AppTheme.veryLightOlive,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildShareStep() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.currentUser;
    if (user == null || _selectedAmount == null) {
      return const Center(
        child: Text('Please login and choose an amount first.'),
      );
    }

    _senderNameController.text = _senderNameController.text.isEmpty
        ? user.name
        : _senderNameController.text;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _senderNameController,
            decoration: const InputDecoration(
              labelText: 'Sender name',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _recipientNameController,
            decoration: const InputDecoration(
              labelText: 'Recipient name',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _recipientEmailController,
            decoration: const InputDecoration(
              labelText: 'Recipient email address',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _messageController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Personal message',
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (_recipientNameController.text.trim().isEmpty ||
                    _recipientEmailController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill recipient name and email'),
                      backgroundColor: AppTheme.errorRed,
                    ),
                  );
                  return;
                }

                final purchase = GiftCardPurchase(
                  id: _firestoreService.generateId(),
                  userId: user.id,
                  userName: user.name,
                  userEmail: user.email,
                  amount: _selectedAmount!,
                  recipientType: _recipientType,
                  senderName: _senderNameController.text.trim(),
                  recipientName: _recipientNameController.text.trim(),
                  recipientEmail: _recipientEmailController.text.trim(),
                  personalMessage: _messageController.text.trim().isEmpty
                      ? null
                      : _messageController.text.trim(),
                  sendDate: null,
                  styleId: _selectedStyleId,
                  status: GiftCardPurchaseStatus.pending,
                  createdAt: DateTime.now(),
                );

                try {
                  await _firestoreService.addGiftCardPurchase(purchase);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Gift card created. Redirecting to payment...'),
                      backgroundColor: AppTheme.successGreen,
                    ),
                  );
                  // TODO: integrate payment gateway here.
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to create gift card: $e'),
                      backgroundColor: AppTheme.errorRed,
                    ),
                  );
                }
              },
              child: const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }
}

