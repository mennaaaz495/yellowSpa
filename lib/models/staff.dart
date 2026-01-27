class Staff {
  final String id;
  final String name;
  final String role;
  final String? bio;
  final String? imageUrl;
  final DateTime createdAt;
  final bool isActive;
  final int? availableFromDay; // 0 = Sunday, 1 = Monday, ..., 6 = Saturday
  final String? availableFromHour; // Format: "HH:MM" (24-hour format)

  Staff({
    required this.id,
    required this.name,
    required this.role,
    this.bio,
    this.imageUrl,
    required this.createdAt,
    this.isActive = true,
    this.availableFromDay,
    this.availableFromHour,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'bio': bio,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
      'availableFromDay': availableFromDay,
      'availableFromHour': availableFromHour,
    };
  }

  factory Staff.fromMap(Map<String, dynamic> map) {
    return Staff(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? '',
      bio: map['bio'],
      imageUrl: map['imageUrl'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      isActive: map['isActive'] ?? true,
      availableFromDay: map['availableFromDay'],
      availableFromHour: map['availableFromHour'],
    );
  }

  Staff copyWith({
    String? id,
    String? name,
    String? role,
    String? bio,
    String? imageUrl,
    DateTime? createdAt,
    bool? isActive,
    int? availableFromDay,
    String? availableFromHour,
  }) {
    return Staff(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      bio: bio ?? this.bio,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      availableFromDay: availableFromDay ?? this.availableFromDay,
      availableFromHour: availableFromHour ?? this.availableFromHour,
    );
  }
}
