/// User entity representing the business domain model
class UserEntity {
  final String id;
  final String googleId;
  final String name;
  final String email;
  final String? photoUrl;
  final String? storeName;
  final String? businessType;
  final String? phone;
  final String? address;
  final String? logoPath;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UserEntity({
    required this.id,
    required this.googleId,
    required this.name,
    required this.email,
    this.photoUrl,
    this.storeName,
    this.businessType,
    this.phone,
    this.address,
    this.logoPath,
    required this.createdAt,
    this.updatedAt,
  });

  /// Check if user has completed onboarding
  bool get hasCompletedOnboarding {
    return storeName != null &&
        storeName!.isNotEmpty &&
        businessType != null &&
        businessType!.isNotEmpty &&
        phone != null &&
        phone!.isNotEmpty &&
        address != null &&
        address!.isNotEmpty;
  }

  /// Create a copy with updated fields
  UserEntity copyWith({
    String? id,
    String? googleId,
    String? name,
    String? email,
    String? photoUrl,
    String? storeName,
    String? businessType,
    String? phone,
    String? address,
    String? logoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      googleId: googleId ?? this.googleId,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      storeName: storeName ?? this.storeName,
      businessType: businessType ?? this.businessType,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      logoPath: logoPath ?? this.logoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'UserEntity(id: $id, name: $name, email: $email, storeName: $storeName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
