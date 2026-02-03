enum MembershipPurchaseStatus { pending, paid, cancelled }

class MembershipPurchase {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String membershipId;
  final String membershipName;
  final double price;
  final MembershipPurchaseStatus status;
  final DateTime createdAt;

  MembershipPurchase({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.membershipId,
    required this.membershipName,
    required this.price,
    this.status = MembershipPurchaseStatus.pending,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'membershipId': membershipId,
      'membershipName': membershipName,
      'price': price,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MembershipPurchase.fromMap(Map<String, dynamic> map) {
    return MembershipPurchase(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userEmail: map['userEmail'] ?? '',
      membershipId: map['membershipId'] ?? '',
      membershipName: map['membershipName'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      status: MembershipPurchaseStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => MembershipPurchaseStatus.pending,
      ),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}

