import 'package:pos_app/domain/entities/user_entity.dart';

/// User model for data layer - handles serialization/deserialization
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.googleId,
    required super.name,
    required super.email,
    super.photoUrl,
    super.storeName,
    super.businessType,
    super.phone,
    super.address,
    super.logoPath,
    required super.createdAt,
    super.updatedAt,
  });

  /// Create UserModel from UserEntity
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      googleId: entity.googleId,
      name: entity.name,
      email: entity.email,
      photoUrl: entity.photoUrl,
      storeName: entity.storeName,
      businessType: entity.businessType,
      phone: entity.phone,
      address: entity.address,
      logoPath: entity.logoPath,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Create UserModel from SQLite map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      googleId: map['google_id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      photoUrl: map['photo_url'] as String?,
      storeName: map['store_name'] as String?,
      businessType: map['business_type'] as String?,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      logoPath: map['logo_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  /// Create UserModel from Google Sign-In data
  factory UserModel.fromGoogleSignIn({
    required String id,
    required String googleId,
    required String name,
    required String email,
    String? photoUrl,
  }) {
    return UserModel(
      id: id,
      googleId: googleId,
      name: name,
      email: email,
      photoUrl: photoUrl,
      createdAt: DateTime.now(),
    );
  }

  /// Convert to SQLite map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'google_id': googleId,
      'name': name,
      'email': email,
      'photo_url': photoUrl,
      'store_name': storeName,
      'business_type': businessType,
      'phone': phone,
      'address': address,
      'logo_path': logoPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Convert to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'googleId': googleId,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'storeName': storeName,
      'businessType': businessType,
      'phone': phone,
      'address': address,
      'logoPath': logoPath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Create copy with updated onboarding data
  UserModel copyWithOnboarding({
    required String storeName,
    required String businessType,
    required String phone,
    required String address,
    String? logoPath,
  }) {
    return UserModel(
      id: id,
      googleId: googleId,
      name: name,
      email: email,
      photoUrl: photoUrl,
      storeName: storeName,
      businessType: businessType,
      phone: phone,
      address: address,
      logoPath: logoPath ?? this.logoPath,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  @override
  UserModel copyWith({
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
    return UserModel(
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
}
