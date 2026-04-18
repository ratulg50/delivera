import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import 'core/storage/offline_queue_store.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_controller.dart';
import 'features/orders/models/offline_order_draft.dart';
import 'features/orders/order_repository.dart';

class DeliveraApp extends StatefulWidget {
  const DeliveraApp({super.key});

  @override
  State<DeliveraApp> createState() => _DeliveraAppState();
}

class _DeliveraAppState extends State<DeliveraApp> {
  late final AuthController _authController;
  late final OrderRepository _orderRepository;
  StreamSubscription<void>? _syncSubscription;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(const SecureStore());
    _orderRepository = OrderRepository(
      authController: _authController,
      queueStore: OfflineQueueStore(),
    );

    _authController.bootstrap();
    _syncSubscription = _orderRepository.startAutoSync().listen((_) {});
  }

  @override
  void dispose() {
    _syncSubscription?.cancel();
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Delivera',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E5B63),
          secondary: const Color(0xFFD97D54),
          surface: const Color(0xFFF8F1E8),
        ),
        useMaterial3: true,
      ),
      home: AnimatedBuilder(
        animation: _authController,
        builder: (context, _) {
          if (_authController.isBootstrapping) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }

          if (!_authController.isAuthenticated) {
            return LoginScreen(controller: _authController);
          }

          return switch (_authController.role) {
            'sales' => SalesDashboard(
                controller: _authController,
                repository: _orderRepository,
              ),
            'delivery' => DeliveryDashboard(
                controller: _authController,
                repository: _orderRepository,
              ),
            _ => UnsupportedRoleScreen(controller: _authController),
          };
        },
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.controller});

  final AuthController controller;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Delivera mobile', style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 8),
                        Text('Sign in with a sales or delivery account.', style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(labelText: 'Email'),
                          validator: (value) => (value == null || value.isEmpty) ? 'Email is required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          decoration: const InputDecoration(labelText: 'Password'),
                          obscureText: true,
                          validator: (value) => (value == null || value.isEmpty) ? 'Password is required' : null,
                        ),
                        const SizedBox(height: 24),
                        ListenableBuilder(
                          listenable: widget.controller,
                          builder: (context, _) {
                            return FilledButton(
                              onPressed: widget.controller.isBusy
                                  ? null
                                  : () async {
                                      if (!_formKey.currentState!.validate()) {
                                        return;
                                      }

                                      final message = await widget.controller.login(
                                        email: _emailController.text.trim(),
                                        password: _passwordController.text,
                                      );

                                      if (!mounted || message == null) {
                                        return;
                                      }

                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                                    },
                              child: Text(widget.controller.isBusy ? 'Signing in...' : 'Login'),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SalesDashboard extends StatefulWidget {
  const SalesDashboard({
    super.key,
    required this.controller,
    required this.repository,
  });

  final AuthController controller;
  final OrderRepository repository;

  @override
  State<SalesDashboard> createState() => _SalesDashboardState();
}

class _SalesDashboardState extends State<SalesDashboard> {
  final _amountController = TextEditingController();
  final _assignedToController = TextEditingController();
  Position? _position;
  XFile? _image;
  bool _submitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    _assignedToController.dispose();
    super.dispose();
  }

  Future<void> _captureLocation() async {
    final permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permission denied.')));
      return;
    }

    final current = await Geolocator.getCurrentPosition();
    setState(() => _position = current);
  }

  Future<void> _captureImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera, imageQuality: 82);
    setState(() => _image = image);
  }

  Future<void> _submit() async {
    if (_position == null || _image == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location and image are required.')));
      return;
    }

    setState(() => _submitting = true);

    final draft = OfflineOrderDraft.create(
      amount: double.tryParse(_amountController.text) ?? 0,
      assignedTo: int.tryParse(_assignedToController.text),
      latitude: _position!.latitude,
      longitude: _position!.longitude,
      imagePath: _image!.path,
    );

    final queued = await widget.repository.createOrder(draft);

    if (!mounted) return;

    setState(() => _submitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(queued
            ? 'API unavailable. Order saved locally and will sync automatically.'
            : 'Order uploaded successfully.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales dashboard'),
        actions: [
          IconButton(onPressed: widget.controller.logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Create order', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Order amount'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _assignedToController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Assign to delivery user ID (optional)'),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _captureLocation,
                        icon: const Icon(Icons.my_location),
                        label: Text(_position == null ? 'Capture GPS' : 'GPS ready'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _captureImage,
                        icon: const Icon(Icons.camera_alt),
                        label: Text(_image == null ? 'Capture image' : 'Image ready'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: Text(_submitting ? 'Saving...' : 'Submit order'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DeliveryDashboard extends StatefulWidget {
  const DeliveryDashboard({
    super.key,
    required this.controller,
    required this.repository,
  });

  final AuthController controller;
  final OrderRepository repository;

  @override
  State<DeliveryDashboard> createState() => _DeliveryDashboardState();
}

class _DeliveryDashboardState extends State<DeliveryDashboard> {
  late Future<List<Map<String, dynamic>>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = widget.repository.fetchAssignedOrders();
  }

  Future<void> _refresh() async {
    setState(() {
      _ordersFuture = widget.repository.fetchAssignedOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery dashboard'),
        actions: [
          IconButton(onPressed: widget.controller.logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _ordersFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const ListView(children: [SizedBox(height: 400, child: Center(child: CircularProgressIndicator()))]);
            }

            final orders = snapshot.data!;

            if (orders.isEmpty) {
              return const ListView(children: [SizedBox(height: 300, child: Center(child: Text('No assigned orders.')))]);
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text('Order #${order['id']}'),
                    subtitle: Text('Status: ${order['status']}  Amount: ${order['amount']}'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'maps') {
                          await widget.repository.openInMaps(
                            latitude: (order['latitude'] as num).toDouble(),
                            longitude: (order['longitude'] as num).toDouble(),
                          );
                          return;
                        }

                        await widget.repository.updateAssignedStatus(
                          orderId: order['id'] as int,
                          status: value,
                        );
                        await _refresh();
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'maps', child: Text('Open in Google Maps')),
                        PopupMenuItem(value: 'assigned', child: Text('Mark assigned')),
                        PopupMenuItem(value: 'delivered', child: Text('Mark delivered')),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class UnsupportedRoleScreen extends StatelessWidget {
  const UnsupportedRoleScreen({super.key, required this.controller});

  final AuthController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Only sales and delivery roles are supported on mobile.'),
            const SizedBox(height: 16),
            FilledButton(onPressed: controller.logout, child: const Text('Logout')),
          ],
        ),
      ),
    );
  }
}