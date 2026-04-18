# Delivera Mobile

This Flutter app is structured as a single role-based client for `sales` and `delivery` users.

Included in this scaffold:

- JWT login and secure token persistence.
- Role-aware routing after bootstrap.
- Sales order creation with GPS, camera capture, and offline fallback queue.
- Delivery order list, Google Maps launch, and status updates.
- Automatic retry for queued order drafts when connectivity returns.

Because Flutter CLI is not available in this environment, this project was created manually and not generated with `flutter create`. After installing Flutter locally, run:

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```
