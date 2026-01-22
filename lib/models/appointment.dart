enum PaymentMethod { cash, visa }
enum AppointmentStatus { pending, confirmed, completed, cancelled }

class Appointment {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String serviceId;
  final String serviceName;
  final String? staffId;
  final String? staffName;
  final DateTime appointmentDate;
  final String timeSlot;
  final PaymentMethod paymentMethod;
  final AppointmentStatus status;
  final String? notes;
  final DateTime createdAt;
  final double totalPrice;

  Appointment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.serviceId,
    required this.serviceName,
    this.staffId,
    this.staffName,
    required this.appointmentDate,
    required this.timeSlot,
    required this.paymentMethod,
    this.status = AppointmentStatus.pending,
    this.notes,
    required this.createdAt,
    required this.totalPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'staffId': staffId,
      'staffName': staffName,
      'appointmentDate': appointmentDate.toIso8601String(),
      'timeSlot': timeSlot,
      'paymentMethod': paymentMethod.name,
      'status': status.name,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'totalPrice': totalPrice,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userEmail: map['userEmail'] ?? '',
      serviceId: map['serviceId'] ?? '',
      serviceName: map['serviceName'] ?? '',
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
    );
  }

  Appointment copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userEmail,
    String? serviceId,
    String? serviceName,
    String? staffId,
    String? staffName,
    DateTime? appointmentDate,
    String? timeSlot,
    PaymentMethod? paymentMethod,
    AppointmentStatus? status,
    String? notes,
    DateTime? createdAt,
    double? totalPrice,
  }) {
    return Appointment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      staffId: staffId ?? this.staffId,
      staffName: staffName ?? this.staffName,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      timeSlot: timeSlot ?? this.timeSlot,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }
}
