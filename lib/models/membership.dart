import 'package:cloud_firestore/cloud_firestore.dart';
class Membership {
  final String id;
  final String name;
  final String description;
  final double price;
  final int durationInDays; // e.g. 30 for "1 month"
  final int sessionsCount;
  final String serviceId; // service that can be redeemed
  final String? serviceName;
  final bool isActive;
  final DateTime createdAt;

  Membership({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationInDays,
    required this.sessionsCount,
    required this.serviceId,
    this.serviceName,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'durationInDays': durationInDays,
      'sessionsCount': sessionsCount,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Membership.fromMap(Map<String, dynamic> map) {
    return Membership(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      durationInDays: map['durationInDays'] ?? 30,
      sessionsCount: map['sessionsCount'] ?? 1,
      serviceId: map['serviceId'] ?? '',
      serviceName: map['serviceName'],
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate() // ✅ Handle Timestamp
          : DateTime.now(),
    );
  }
}

