class UserEntity {
  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    this.fcmToken,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final bool isActive;
  final String? fcmToken;
}

class WalletEntity {
  const WalletEntity({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.currentBalance,
  });

  final int id;
  final int userId;
  final String name;
  final String type; // 'bank' | 'cash'
  final int initialBalance;
  final int currentBalance;

  bool get isBank => type == 'bank';
  bool get isCash => type == 'cash';
}

class CategoryEntity {
  const CategoryEntity({
    required this.id,
    required this.userId,
    this.parentId,
    required this.name,
    required this.type,
    required this.icon,
    required this.colorHex,
  });

  final int id;
  final int userId;
  final int? parentId;
  final String name;
  final String type; // 'income' | 'expense'
  final String icon;
  final String colorHex;
}

class AuthSessionEntity {
  const AuthSessionEntity({
    required this.user,
    required this.wallets,
    required this.categories,
  });

  final UserEntity user;
  final List<WalletEntity> wallets;
  final List<CategoryEntity> categories;

  int get totalBalance =>
      wallets.fold<int>(0, (sum, w) => sum + w.currentBalance);

  WalletEntity? get bankWallet =>
      wallets.where((w) => w.isBank).firstOrNull;

  WalletEntity? get cashWallet =>
      wallets.where((w) => w.isCash).firstOrNull;
}
