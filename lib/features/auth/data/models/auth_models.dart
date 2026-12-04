import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/auth_entities.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    required super.isActive,
    super.fcmToken,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      role: (json['role'] as String?) ?? 'user',
      isActive: (json['is_active'] as bool?) ?? true,
      fcmToken: json['fcm_token'] as String?,
    );
  }
}

class WalletModel extends WalletEntity {
  const WalletModel({
    required super.id,
    required super.userId,
    required super.name,
    required super.type,
    required super.initialBalance,
    required super.currentBalance,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      name: json['name'] as String,
      type: json['type'] as String,
      initialBalance: (json['initial_balance'] as num?)?.toInt() ?? 0,
      currentBalance: (json['current_balance'] as num?)?.toInt() ?? 0,
    );
  }

  CachedWalletsCompanion toCompanion() {
    return CachedWalletsCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      type: Value(type),
      initialBalance: Value(initialBalance),
      currentBalance: Value(currentBalance),
      updatedAt: Value(DateTime.now()),
    );
  }
}

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.userId,
    super.parentId,
    required super.name,
    required super.type,
    required super.icon,
    required super.colorHex,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      parentId: (json['parent_id'] as num?)?.toInt(),
      name: json['name'] as String,
      type: json['type'] as String,
      icon: (json['icon'] as String?) ?? 'category',
      colorHex: (json['color_hex'] as String?) ?? '#1C1B1B',
    );
  }

  CachedCategoriesCompanion toCompanion() {
    return CachedCategoriesCompanion(
      id: Value(id),
      userId: Value(userId),
      parentId: Value(parentId),
      name: Value(name),
      type: Value(type),
      icon: Value(icon),
      colorHex: Value(colorHex),
    );
  }
}

class AuthResponseModel {
  const AuthResponseModel({
    required this.token,
    required this.user,
    required this.wallets,
    required this.categories,
  });

  final String? token;
  final UserModel user;
  final List<WalletModel> wallets;
  final List<CategoryModel> categories;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    final walletsJson = (data['wallets'] as List<dynamic>?) ?? const [];
    final categoriesJson = (data['categories'] as List<dynamic>?) ?? const [];

    return AuthResponseModel(
      token: data['token'] as String?,
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      wallets: walletsJson
          .map((e) => WalletModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      categories: categoriesJson
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  AuthSessionEntity toEntity() {
    return AuthSessionEntity(
      user: user,
      wallets: wallets,
      categories: categories,
    );
  }
}
