import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/presentation/auth_controller.dart';

class AppNotificationEntity {
  const AppNotificationEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.readAt,
  });

  final int id;
  final String type;
  final String title;
  final String body;
  final String createdAt;
  final String? readAt;

  bool get isRead => readAt != null;

  factory AppNotificationEntity.fromJson(Map<String, dynamic> json) {
    return AppNotificationEntity(
      id: (json['id'] as num).toInt(),
      type: (json['type'] as String?) ?? 'info',
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      createdAt: (json['created_at'] as String?) ?? '',
      readAt: json['read_at'] as String?,
    );
  }
}

class NotificationsFeed {
  const NotificationsFeed({
    required this.items,
    required this.unreadCount,
  });

  final List<AppNotificationEntity> items;
  final int unreadCount;

  static const empty = NotificationsFeed(items: [], unreadCount: 0);
}

class NotificationsRepository {
  const NotificationsRepository(this._dio);

  final Dio _dio;

  Future<NotificationsFeed> fetchNotifications() async {
    final res = await _dio.get<Map<String, dynamic>>('/notifications');
    final body = res.data ?? const {};
    final list = (body['data'] as List<dynamic>?) ?? const [];
    final items = list
        .map((e) => AppNotificationEntity.fromJson(e as Map<String, dynamic>))
        .toList();
    final unread = (body['meta']?['unread_count'] as num?)?.toInt() ?? 0;
    return NotificationsFeed(items: items, unreadCount: unread);
  }

  Future<void> markRead(int id) async {
    await _dio.patch<Map<String, dynamic>>('/notifications/$id/read');
  }

  Future<void> markAllRead() async {
    await _dio.patch<Map<String, dynamic>>('/notifications/read-all');
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(dioProvider)),
);

final notificationsControllerProvider =
    AsyncNotifierProvider<NotificationsController, NotificationsFeed>(
  NotificationsController.new,
);

class NotificationsController extends AsyncNotifier<NotificationsFeed> {
  @override
  Future<NotificationsFeed> build() async {
    final session = ref.watch(authControllerProvider).valueOrNull;
    if (session == null) return NotificationsFeed.empty;
    try {
      return await ref.read(notificationsRepositoryProvider).fetchNotifications();
    } catch (_) {
      return NotificationsFeed.empty;
    }
  }

  Future<void> refresh() async {
    final repo = ref.read(notificationsRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(repo.fetchNotifications);
  }

  Future<void> markRead(int id) async {
    await ref.read(notificationsRepositoryProvider).markRead(id);
    await refresh();
  }

  Future<void> markAllRead() async {
    await ref.read(notificationsRepositoryProvider).markAllRead();
    await refresh();
  }
}
