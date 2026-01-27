enum PaymentMethod { cash, visa }
enum AppointmentStatus { pending, confirmed, completed, cancelled }

class AppointmentService {
  final String serviceId;
  final String serviceName;
  final double price;

  AppointmentService({
    required this.serviceId,
    required this.serviceName,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'serviceId': serviceId,
      'serviceName': serviceName,
      'price': price,
    };
  }

  factory AppointmentService.fromMap(Map<String, dynamic> map) {
    return AppointmentService(
      serviceId: map['serviceId'] ?? '',
      serviceName: map['serviceName'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
    );
  }
}

class Appointment {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String serviceId; // For backward compatibility
  final String serviceName; // For backward compatibility
  final List<AppointmentService> services; // New: multiple services
  final String? staffId;
  final String? staffName;
  final DateTime appointmentDate;
  final String timeSlot;
  final PaymentMethod paymentMethod;
  final AppointmentStatus status;
  final String? notes;
  final DateTime createdAt;
  final double totalPrice;

  // Reviews
  final bool hasReview;
  final double? staffRating; // Average or single rating for this booking

  // Group bookings
  final int guestCount; // Includes main customer
  final List<String>? guestNames; // Extra guest names (excluding main customer)
  final String? groupId; // For linking multiple appointments if needed

  Appointment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    String? serviceId,
    String? serviceName,
    List<AppointmentService>? services,
    this.staffId,
    this.staffName,
    required this.appointmentDate,
    required this.timeSlot,
    required this.paymentMethod,
    this.status = AppointmentStatus.pending,
    this.notes,
    required this.createdAt,
    required this.totalPrice,
    this.hasReview = false,
    this.staffRating,
    this.guestCount = 1,
    this.guestNames,
    this.groupId,
  })  : serviceId = serviceId ?? (services?.isNotEmpty == true ? services!.first.serviceId : ''),
        serviceName = serviceName ?? (services?.isNotEmpty == true ? services!.first.serviceName : ''),
        services = services ?? (serviceId != null && serviceName != null
            ? [AppointmentService(serviceId: serviceId, serviceName: serviceName, price: totalPrice)]
            : []);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'serviceId': serviceId, // For backward compatibility
      'serviceName': serviceName, // For backward compatibility
      'services': services.map((s) => s.toMap()).toList(),
      'staffId': staffId,
      'staffName': staffName,
      'appointmentDate': appointmentDate.toIso8601String(),
      'timeSlot': timeSlot,
      'paymentMethod': paymentMethod.name,
      'status': status.name,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'totalPrice': totalPrice,
      'hasReview': hasReview,
      'staffRating': staffRating,
      'guestCount': guestCount,
      'guestNames': guestNames,
      'groupId': groupId,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    List<AppointmentService> servicesList = [];
    if (map['services'] != null && map['services'] is List) {
      servicesList = (map['services'] as List)
          .map((s) => AppointmentService.fromMap(s as Map<String, dynamic>))
          .toList();
    } else {
      // Backward compatibility: create from old serviceId/serviceName
      final serviceId = map['serviceId'] ?? '';
      final serviceName = map['serviceName'] ?? '';
      final totalPrice = (map['totalPrice'] ?? 0).toDouble();
      if (serviceId.isNotEmpty && serviceName.isNotEmpty) {
        servicesList = [AppointmentService(
          serviceId: serviceId,
          serviceName: serviceName,
          price: totalPrice,
        )];
      }
    }

    return Appointment(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userEmail: map['userEmail'] ?? '',
      services: servicesList,
      staffId: map['staffId'],
      staffName: map['staffName'],
      appointmentDate: map['appointmentDate'] != null
          ? DateTime.parse(map['appointmentDate'])
          : DateTime.now(),
      timeSlot: map['timeSlot'] ?? '',
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == map['paymentMethod'],
        orElse: () => PaymentMethod.cash,
      ),
      status: AppointmentStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AppointmentStatus.pending,
      ),
      notes: map['notes'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      hasReview: map['hasReview'] ?? false,
      staffRating: map['staffRating'] != null
          ? (map['staffRating'] as num).toDouble()
          : null,
      guestCount: map['guestCount'] ?? 1,
      guestNames: map['guestNames'] != null
          ? List<String>.from(map['guestNames'] as List)
          : null,
      groupId: map['groupId'],
    );
  }

  Appointment copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userEmail,
    String? serviceId,
    String? serviceName,
    List<AppointmentService>? services,
    String? staffId,
    String? staffName,
    DateTime? appointmentDate,
    String? timeSlot,
    PaymentMethod? paymentMethod,
    AppointmentStatus? status,
    String? notes,
    DateTime? createdAt,
    double? totalPrice,
    bool? hasReview,
    double? staffRating,
    int? guestCount,
    List<String>? guestNames,
    String? groupId,
  }) {
    return Appointment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      services: services ?? this.services,
      staffId: staffId ?? this.staffId,
      staffName: staffName ?? this.staffName,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      timeSlot: timeSlot ?? this.timeSlot,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      totalPrice: totalPrice ?? this.totalPrice,
      hasReview: hasReview ?? this.hasReview,
      staffRating: staffRating ?? this.staffRating,
      guestCount: guestCount ?? this.guestCount,
      guestNames: guestNames ?? this.guestNames,
      groupId: groupId ?? this.groupId,
    );
  }
}
