enum GiftCardRecipientType { self, gift }

enum GiftCardPurchaseStatus { pending, paid, cancelled }

class GiftCardPurchase {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final double amount;
  final String currency;
  final GiftCardRecipientType recipientType;
  final String senderName;
  final String recipientName;
  final String recipientEmail;
  final String? personalMessage;
  final DateTime? sendDate;
  final String? styleId;
  final GiftCardPurchaseStatus status;
  final DateTime createdAt;

  GiftCardPurchase({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.amount,
    this.currency = 'SAR',
    required this.recipientType,
    required this.senderName,
    required this.recipientName,
    required this.recipientEmail,
    this.personalMessage,
    this.sendDate,
    this.styleId,
    this.status = GiftCardPurchaseStatus.pending,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'amount': amount,
      'currency': currency,
      'recipientType': recipientType.name,
      'senderName': senderName,
      'recipientName': recipientName,
      'recipientEmail': recipientEmail,
      'personalMessage': personalMessage,
      'sendDate': sendDate?.toIso8601String(),
      'styleId': styleId,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory GiftCardPurchase.fromMap(Map<String, dynamic> map) {
    return GiftCardPurchase(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userEmail: map['userEmail'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      currency: map['currency'] ?? 'SAR',
      recipientType: GiftCardRecipientType.values.firstWhere(
        (e) => e.name == map['recipientType'],
        orElse: () => GiftCardRecipientType.self,
      ),
      senderName: map['senderName'] ?? '',
      recipientName: map['recipientName'] ?? '',
      recipientEmail: map['recipientEmail'] ?? '',
      personalMessage: map['personalMessage'],
      sendDate: map['sendDate'] != null
          ? DateTime.parse(map['sendDate'])
          : null,
      styleId: map['styleId'],
      status: GiftCardPurchaseStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => GiftCardPurchaseStatus.pending,
      ),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}

