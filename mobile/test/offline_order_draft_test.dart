import 'package:delivera_mobile/features/orders/models/offline_order_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('creates a retry-safe draft with an idempotency key', () {
    final draft = OfflineOrderDraft.create(
      amount: 250,
      latitude: 23.8103,
      longitude: 90.4125,
      imagePath: '/tmp/order.jpg',
    );

    expect(draft.idempotencyKey, isNotEmpty);
    expect(draft.amount, 250);
    expect(draft.synced, isFalse);
  });
}