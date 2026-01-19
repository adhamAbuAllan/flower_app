import 'dart:convert';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../api/api_constants.dart';
import '../status/order_tracking_state.dart';

class OrderTrackingNotifier extends StateNotifier<OrderTrackingState> {
  OrderTrackingNotifier() : super(OrderTrackingState());

  Future<void> fetchOrderStatus(String orderId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await http.get(
        Uri.parse('${ServerConfig.getOrderStatus}/$orderId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          final statusId = data['data']['status_id'];
          final statusText = data['data']['status'];

          state = state.copyWith(
            isLoading: false,
            orderId: orderId,
            statusId: statusId,
            statusText: statusText,
          );

          // If status is 5 (Delivered), we might want to clear the order_id eventually
          // but let's keep it for now so the user can see the "Done" screen.
        } else {
          state = state.copyWith(
            isLoading: false,
            error: data['msg'] ?? 'Failed to get status',
          );
        }
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> clearTracking() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('active_order_id');
    state = OrderTrackingState();
  }
}

final orderTrackingProvider =
    StateNotifierProvider<OrderTrackingNotifier, OrderTrackingState>((ref) {
      return OrderTrackingNotifier();
    });
