import 'package:uuid/uuid.dart';

class OfflineOrderDraft {
  OfflineOrderDraft({
    required this.idempotencyKey,
    required this.amount,
    required this.latitude,
    required this.longitude,
    required this.imagePath,
    required this.createdAt,
    this.assignedTo,
    this.synced = false,
    this.attempts = 0,
  });

  factory OfflineOrderDraft.create({
    required double amount,
    required double latitude,
    required double longitude,
    required String imagePath,
    int? assignedTo,
  }) {
    return OfflineOrderDraft(
      idempotencyKey: const Uuid().v4(),
      amount: amount,
      latitude: latitude,
      longitude: longitude,
      imagePath: imagePath,
      assignedTo: assignedTo,
      createdAt: DateTime.now(),
    );
  }

  factory OfflineOrderDraft.fromMap(Map<String, Object?> map) {
    return OfflineOrderDraft(
      idempotencyKey: map['idempotency_key'] as String,
      amount: (map['amount'] as num).toDouble(),
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      imagePath: map['image_path'] as String,
      assignedTo: map['assigned_to'] as int?,
      synced: (map['synced'] as int) == 1,
      attempts: map['attempts'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  final String idempotencyKey;
  final double amount;
  final double latitude;
  final double longitude;
  final String imagePath;
  final int? assignedTo;
  final bool synced;
  final int attempts;
  final DateTime createdAt;

  Map<String, Object?> toMap() {
    return {
      'idempotency_key': idempotencyKey,
      'amount': amount,
      'latitude': latitude,
      'longitude': longitude,
      'image_path': imagePath,
      'assigned_to': assignedTo,
      'synced': synced ? 1 : 0,
      'attempts': attempts,
      'created_at': createdAt.toIso8601String(),
    };
  }
}