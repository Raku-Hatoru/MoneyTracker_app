import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/entities/auth_entities.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/categories_repository.dart';

final categoriesControllerProvider =
    AsyncNotifierProvider<CategoriesController, List<CategoryEntity>>(
  CategoriesController.new,
);

class CategoriesController extends AsyncNotifier<List<CategoryEntity>> {
  @override
  FutureOr<List<CategoryEntity>> build() async {
    final session = ref.watch(authControllerProvider).valueOrNull;
    if (session == null) return const [];

    final repo = ref.read(categoriesRepositoryProvider);
    final cached = await repo.getCachedCategories();
    if (cached.isNotEmpty) {
      unawaited(refreshSilently());
      return cached;
    }

    try {
      return await repo.fetchCategories();
    } catch (_) {
      return session.categories;
    }
  }

  Future<void> refreshSilently() async {
    final repo = ref.read(categoriesRepositoryProvider);
    try {
      final fresh = await repo.fetchCategories();
      state = AsyncData(fresh);
    } catch (_) {}
  }

  Future<void> refresh() async {
    final repo = ref.read(categoriesRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(repo.fetchCategories);
  }

  Future<void> createCategory({
    required String name,
    required String type,
    int? parentId,
    required String icon,
    required String colorHex,
  }) async {
    final repo = ref.read(categoriesRepositoryProvider);
    await repo.createCategory(
      name: name,
      type: type,
      parentId: parentId,
      icon: icon,
      colorHex: colorHex,
    );
    final fresh = await repo.fetchCategories();
    state = AsyncData(fresh);
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    required String type,
    int? parentId,
    required String icon,
    required String colorHex,
  }) async {
    final repo = ref.read(categoriesRepositoryProvider);
    await repo.updateCategory(
      id: id,
      name: name,
      type: type,
      parentId: parentId,
      icon: icon,
      colorHex: colorHex,
    );
    final fresh = await repo.fetchCategories();
    state = AsyncData(fresh);
  }

  Future<void> deleteCategory(int id) async {
    final repo = ref.read(categoriesRepositoryProvider);
    await repo.deleteCategory(id);
    final fresh = await repo.fetchCategories();
    state = AsyncData(fresh);
  }
}
