import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/offline_queue_store.dart';
import '../auth/auth_controller.dart';
import 'models/offline_order_draft.dart';

class OrderRepository {
  OrderRepository({
    required this.authController,
    required this.queueStore,
  }) : _dio = Dio(
          BaseOptions(
            baseUrl: const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000/api/v1'),
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
          ),
        );

  final AuthController authController;
  final OfflineQueueStore queueStore;
  final Dio _dio;

  Stream<void> startAutoSync() async* {
    await syncPendingDrafts();

    await for (final _ in Connectivity().onConnectivityChanged) {
      await syncPendingDrafts();
      yield null;
    }
  }

  Future<bool> createOrder(OfflineOrderDraft draft) async {
    try {
      await _sendDraft(draft);
      return false;
    } catch (_) {
      await queueStore.enqueue(draft);
      return true;
    }
  }

  Future<void> syncPendingDrafts() async {
    final drafts = await queueStore.pendingDrafts();

    for (final draft in drafts) {
      try {
        await _sendDraft(draft);
        await queueStore.markSynced(draft.idempotencyKey);
      } catch (_) {
        await queueStore.incrementAttempts(draft.idempotencyKey);
      }
    }
  }

  Future<List<Map<String, dynamic>>> fetchAssignedOrders() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/assigned-orders',
      options: Options(headers: authController.authHeaders()),
    );

    final data = response.data?['data'] as List<dynamic>? ?? const [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<void> updateAssignedStatus({required int orderId, required String status}) async {
    await _dio.patch<void>(
      '/assigned-orders/$orderId/status',
      data: {'status': status},
      options: Options(headers: authController.authHeaders()),
    );
  }

  Future<void> openInMaps({required double latitude, required double longitude}) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _sendDraft(OfflineOrderDraft draft) async {
    final formData = FormData.fromMap({
      'latitude': draft.latitude,
      'longitude': draft.longitude,
      'amount': draft.amount,
      'assigned_to': draft.assignedTo,
      'idempotency_key': draft.idempotencyKey,
      'image': await MultipartFile.fromFile(
        draft.imagePath,
        filename: File(draft.imagePath).uri.pathSegments.last,
      ),
    });

    await _dio.post<void>(
      '/orders',
      data: formData,
      options: Options(headers: {
        ...authController.authHeaders(),
        'X-Idempotency-Key': draft.idempotencyKey,
      }),
    );
  }
}