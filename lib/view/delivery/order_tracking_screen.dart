import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../controllers/providers/order_tracking_notifier.dart';
import '../../helper/app_colors.dart';
import '../home/occasions_screen.dart';

class OrderTrackingScreen extends ConsumerStatefulWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(orderTrackingProvider.notifier)
          .fetchOrderStatus(widget.orderId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trackingState = ref.watch(orderTrackingProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(
          color: AppColors.primaryText,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'تتبع طلبك',
          style: TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: trackingState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : trackingState.statusId == 6
          ? _buildCancelledUI()
          : trackingState.error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'خطأ: ${trackingState.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref
                        .read(orderTrackingProvider.notifier)
                        .fetchOrderStatus(widget.orderId),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () => ref
                  .read(orderTrackingProvider.notifier)
                  .fetchOrderStatus(widget.orderId),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'رقم الطلب: #${widget.orderId}',
                      style: const TextStyle(
                        fontSize: 18,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 40),
                    _buildTimeline(trackingState.statusId),
                    const SizedBox(height: 60),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          if (trackingState.statusId == 5) {
                            ref
                                .read(orderTrackingProvider.notifier)
                                .clearTracking();
                          }
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const OccasionsScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'العودة للرئيسية',
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildCancelledUI() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(50),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.redAccent,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'تم إلغاء طلبك',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'نعتذر، لقد تم إلغاء هذا الطلب. يمكنك العودة واختيار هدية أخرى.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(orderTrackingProvider.notifier).clearTracking();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const OccasionsScreen(),
                    ),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'العودة للرئيسية',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(int currentStatus) {
    return Column(
      children: [
        _buildStep(
          title: 'تم إرسال طلبك',
          subtitle: currentStatus >= 1 ? 'مكتمل' : 'قيد الانتظار',
          icon: Icons.send,
          isActive: currentStatus >= 1,
          isCompleted: currentStatus > 1,
          showLine: true,
        ),
        _buildStep(
          title: 'تم تأكيد طلبك',
          subtitle: currentStatus >= 2
              ? 'مكتمل'
              : currentStatus == 1
              ? 'قيد التنفيذ...'
              : 'قيد الانتظار',
          icon: Icons.check_circle_outline,
          isActive: currentStatus >= 2,
          isCompleted: currentStatus > 2,
          showLine: true,
        ),
        _buildStep(
          title: 'جاري تحضير طلبك',
          subtitle: currentStatus >= 3
              ? 'مكتمل'
              : currentStatus == 2
              ? 'قيد التنفيذ...'
              : 'قيد الانتظار',
          icon: Icons.card_giftcard,
          isActive: currentStatus >= 3,
          isCompleted: currentStatus > 3,
          showLine: true,
        ),
        _buildStep(
          title: 'طلبك قيد التوصيل',
          subtitle: currentStatus >= 4
              ? 'مكتمل'
              : currentStatus == 3
              ? 'قيد التنفيذ...'
              : 'قيد الانتظار',
          icon: Icons.delivery_dining,
          isActive: currentStatus >= 4,
          isCompleted: currentStatus > 4,
          showLine: true,
        ),
        _buildStep(
          title: 'تم إستيلام طلبك',
          subtitle: currentStatus == 5 ? 'مكتمل' : 'قيد الانتظار',
          icon: Icons.home,
          isActive: currentStatus == 5,
          isCompleted: false,
          showLine: false,
        ),
      ],
    );
  }

  Widget _buildStep({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isActive,
    required bool isCompleted,
    required bool showLine,
  }) {
    final textColor = isActive
        ? AppColors.primaryText
        : AppColors.secondaryText;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary.withOpacity(0.5)
                      : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isActive ? AppColors.primary : AppColors.border,
                    width: 2,
                  ),
                ),
                child: Icon(
                  isCompleted ? Icons.check : icon,
                  color: isActive ? Colors.white : AppColors.border,
                  size: 24,
                ),
              ),
              if (showLine)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? AppColors.primary : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: isActive
                        ? AppColors.primary
                        : AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
