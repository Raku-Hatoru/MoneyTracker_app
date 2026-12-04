import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/dio_client.dart';
import '../../auth/data/models/auth_models.dart';
import '../../auth/domain/entities/auth_entities.dart';

class CategoriesRepository {
  const CategoriesRepository({
    required this.dio,
    required this.database,
  });

  final Dio dio;
  final AppDatabase database;

  Future<List<CategoryEntity>> fetchCategories() async {
    final response = await dio.get<Map<String, dynamic>>('/categories');
    final list = (response.data?['data'] as List<dynamic>?) ?? const [];
    final categories = list
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
    await database.replaceCategories(
      categories.map((c) => c.toCompanion()).toList(),
    );
    return categories;
  }

  Future<CategoryEntity> createCategory({
    required String name,
    required String type,
    int? parentId,
    required String icon,
    required String colorHex,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/categories',
      data: {
        'name': name,
        'type': type,
        'parent_id': parentId,
        'icon': icon,
        'color_hex': colorHex,
      },
    );
    return CategoryModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<CategoryEntity> updateCategory({
    required int id,
    required String name,
    required String type,
    int? parentId,
    required String icon,
    required String colorHex,
  }) async {
    final response = await dio.put<Map<String, dynamic>>(
      '/categories/$id',
      data: {
        'name': name,
        'type': type,
        'parent_id': parentId,
        'icon': icon,
        'color_hex': colorHex,
      },
    );
    return CategoryModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<void> deleteCategory(int id) async {
    await dio.delete<Map<String, dynamic>>('/categories/$id');
  }

  Future<List<CategoryEntity>> getCachedCategories() async {
    final rows = await database.getAllCategories();
    return rows
        .map(
          (r) => CategoryEntity(
            id: r.id,
            userId: r.userId,
            parentId: r.parentId,
            name: r.name,
            type: r.type,
            icon: r.icon,
            colorHex: r.colorHex,
          ),
        )
        .toList();
  }
}

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  return CategoriesRepository(
    dio: ref.watch(dioProvider),
    database: ref.watch(appDatabaseProvider),
  );
});
