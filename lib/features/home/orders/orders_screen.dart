import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/data/models/restaurant_models.dart';
import 'package:food_delivery/features/home/orders/chat_screen.dart';
import 'package:food_delivery/shared/widgets/shared_widgets.dart';
import 'viewmodel/orders_viewmodel.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersViewModel>().init();
    });
  }

  void _showActiveOrdersSheet(BuildContext context, OrdersViewModel vm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ActiveOrdersBottomSheet(
        orders: vm.activeOrders,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('My Orders', style: AppTextStyles.h3),
        centerTitle: false,
      ),
      body: Consumer<OrdersViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) return const _OrdersShimmer();
          if (vm.hasError) {
            return _ErrorView(onRetry: vm.refresh);
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: vm.refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                if (vm.hasActiveOrders && vm.activeOrder != null) ...[
                  _SectionLabel(label: '🔴 Live Orders'),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _showActiveOrdersSheet(context, vm),
                    child: _ActiveOrderCard(order: vm.activeOrder!),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to view all active orders and tracking details',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),
                ],

                _SectionLabel(label: 'Past Orders'),
                const SizedBox(height: 12),
                if (vm.pastOrders.isEmpty)
                  _EmptyOrders()
                else
                  ...vm.pastOrders.map((o) => _PastOrderCard(order: o)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ActiveOrdersBottomSheet extends StatelessWidget {
  final List<OrderModel> orders;
  const _ActiveOrdersBottomSheet({required this.orders});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 72,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.textHint.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Active Orders',
                          style: AppTextStyles.h3,
                        ),
                      ),
                      Text(
                        '${orders.length} ${orders.length == 1 ? 'order' : 'orders'}',
                        style: AppTextStyles.bodyMd
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return _ActiveOrderListItem(
                        order: order,
                        onTap: () => _OrderTrackingSheet.open(context, order),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ActiveOrderListItem extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _ActiveOrderListItem({
    required this.order,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.md,
      child: InkWell(
        borderRadius: AppRadius.md,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              AppNetworkImage(
                url: order.restaurantImageUrl,
                width: 56,
                height: 56,
                borderRadius: AppRadius.sm,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.restaurantName, style: AppTextStyles.h4),
                    const SizedBox(height: 4),
                    Text(
                      '${order.itemCount} item${order.itemCount > 1 ? 's' : ''} • ${order.totalLabel}',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.status.label,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderTrackingSheet extends StatelessWidget {
  final String orderId;
  final OrderModel initialOrder;

  const _OrderTrackingSheet({
    required this.orderId,
    required this.initialOrder,
  });

  static void open(BuildContext context, OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OrderTrackingSheet(
        orderId: order.id,
        initialOrder: order,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 72,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.textHint.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Order Tracking',
                          style: AppTextStyles.h3,
                        ),
                      ),
                      Text(
                        'Live',
                        style: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: StreamBuilder<OrderModel>(
                    stream: context.read<OrdersViewModel>().trackOrder(orderId),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'Unable to load tracking details.',
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final order = snapshot.data!;
                      return ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        children: [
                          _ActiveOrderCard(order: order),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: AppRadius.lg,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Delivery details', style: AppTextStyles.h4),
                                const SizedBox(height: 12),
                                Text(order.deliveryAddress, style: AppTextStyles.bodyMd),
                                const SizedBox(height: 14),
                                if (order.driverName != null) ...[
                                  Text('Delivery person', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                                  const SizedBox(height: 4),
                                  Text(order.driverName!, style: AppTextStyles.label),
                                ],
                                if (order.driverPhone != null) ...[
                                  const SizedBox(height: 14),
                                  Text('Phone', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                                  const SizedBox(height: 4),
                                  Text(order.driverPhone!, style: AppTextStyles.bodyMd),
                                ],
                                const SizedBox(height: 18),
                                if (order.trackingChatId != null)
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.of(context).push(MaterialPageRoute(
                                          builder: (_) => ChatScreen(
                                            chatId: order.trackingChatId!,
                                            title: 'Chat with Driver',
                                          ),
                                        ));
                                      },
                                      icon: const Icon(Icons.chat_rounded),
                                      label: Text('Chat with driver', style: AppTextStyles.label.copyWith(color: Colors.white)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  Text(
                                    'Driver chat is not available for this order.',
                                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// _ActiveOrderCard
// ─────────────────────────────────────────────
class _ActiveOrderCard extends StatelessWidget {
  final OrderModel order;
  const _ActiveOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final steps = [
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.onTheWay,
      OrderStatus.delivered,
    ];
    final currentStep = steps.indexOf(order.status);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lg,
        boxShadow: AppShadows.elevated,
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                AppNetworkImage(
                  url: order.restaurantImageUrl,
                  width: 48,
                  height: 48,
                  borderRadius: AppRadius.sm,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.restaurantName, style: AppTextStyles.h4),
                      const SizedBox(height: 2),
                      Text(
                        '${order.itemCount} item${order.itemCount > 1 ? 's' : ''} • ${order.totalLabel}',
                        style: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: AppRadius.full,
                  ),
                  child: Text(
                    '${order.status.emoji} ${order.status.label}',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),

          // Progress bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                Row(
                  children: List.generate(steps.length, (i) {
                    final isActive = i <= currentStep;
                    return Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.primary
                                  : AppColors.surfaceVariant,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                steps[i].emoji,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          if (i < steps.length - 1)
                            Expanded(
                              child: Container(
                                height: 2,
                                color: i < currentStep
                                    ? AppColors.primary
                                    : AppColors.surfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(steps.length, (i) {
                    return Expanded(
                      child: Text(
                        steps[i].label,
                        style: AppTextStyles.caption.copyWith(
                          color: i <= currentStep
                              ? AppColors.primary
                              : AppColors.textHint,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          // Driver info
          if (order.driverName != null) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                        child: Text('🛵',
                            style: TextStyle(fontSize: 18))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your driver',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.textSecondary)),
                        Text(order.driverName!,
                            style: AppTextStyles.label),
                      ],
                    ),
                  ),
                  if (order.driverPhone != null)
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.phone_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// _PastOrderCard
// ─────────────────────────────────────────────
class _PastOrderCard extends StatelessWidget {
  final OrderModel order;
  const _PastOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final isDelivered = order.status == OrderStatus.delivered;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.md,
        boxShadow: AppShadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            AppNetworkImage(
              url: order.restaurantImageUrl,
              width: 56,
              height: 56,
              borderRadius: AppRadius.sm,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.restaurantName, style: AppTextStyles.h4),
                  const SizedBox(height: 3),
                  Text(
                    '${order.itemCount} item${order.itemCount > 1 ? 's' : ''} • ${order.totalLabel}',
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _formatDate(order.createdAt),
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textHint),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isDelivered ? AppColors.success : AppColors.error)
                        .withOpacity(0.1),
                    borderRadius: AppRadius.full,
                  ),
                  child: Text(
                    '${order.status.emoji} ${order.status.label}',
                    style: AppTextStyles.caption.copyWith(
                      color: isDelivered
                          ? AppColors.success
                          : AppColors.error,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (isDelivered)
                  GestureDetector(
                    onTap: () {},
                    child: Text(
                      'Reorder',
                      style: AppTextStyles.label
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays} days ago';
  }
}

// ─────────────────────────────────────────────
// Supporting widgets
// ─────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(label, style: AppTextStyles.h3);
  }
}

class _EmptyOrders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            const Text('📦', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text('No orders yet', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Text(
              'Start ordering and your history will appear here',
              style: AppTextStyles.bodyMd
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('😕', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Could not load orders', style: AppTextStyles.h3),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.full),
            ),
            child: Text('Retry', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }
}

class _OrdersShimmer extends StatelessWidget {
  const _OrdersShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppShimmer(width: 120, height: 20, borderRadius: AppRadius.xs),
          const SizedBox(height: 16),
          const AppShimmer(
              width: double.infinity, height: 180, borderRadius: AppRadius.lg),
          const SizedBox(height: 28),
          const AppShimmer(width: 100, height: 20, borderRadius: AppRadius.xs),
          const SizedBox(height: 16),
          ...List.generate(
              3,
              (_) => const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: AppShimmer(
                        width: double.infinity,
                        height: 80,
                        borderRadius: AppRadius.md),
                  )),
        ],
      ),
    );
  }
}