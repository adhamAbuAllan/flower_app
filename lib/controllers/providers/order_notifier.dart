import 'dart:convert';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../api/api_constants.dart';
import '../status/order_state.dart';

class OrderNotifier extends StateNotifier<OrderState> {
  OrderNotifier() : super(OrderState.initial()) {
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId != null) {
      state = state.copyWith(userId: userId);
    }
  }

  Future<void> createOrder({
    required String? name,
    required String phone,
    required String cityId,
    required String address,
    required String orderStatusId,
    required String haveACardGift,
    required String deliveryTime,
    required String paymentMethod,
    required String productId,
    String? giftMessage,
  }) async {
    state = state.copyWith(isLoading: true, error: null, isSuccess: false);

    try {
      String? currentUserId = state.userId;

      // 1. Create user if not exists
      if (currentUserId == null) {
        if (name == null || name.isEmpty) {
          state = state.copyWith(
            isLoading: false,
            error: 'Name is required for new users',
          );
          return;
        }

        final userResponse = await http.post(
          Uri.parse('${ServerConfig.createUser}?name=$name&phone=$phone'),
        );

        if (userResponse.statusCode == 200) {
          final userData = json.decode(userResponse.body);
          if (userData['status'] == true) {
            currentUserId = userData['data']['id'].toString();
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('user_id', currentUserId);
            await prefs.setString('phone', phone);
            state = state.copyWith(userId: currentUserId);
          } else {
            state = state.copyWith(
              isLoading: false,
              error: userData['msg'] ?? 'Failed to create user',
            );
            return;
          }
        } else {
          state = state.copyWith(
            isLoading: false,
            error: 'User creation failed: ${userResponse.statusCode}',
          );
          return;
        }
      }

      // 2. Create order
      final orderUrl = Uri.parse(
        '${ServerConfig.createOrder}?'
        'user_id=$currentUserId&'
        'product_id=$productId&'
        'city_id=$cityId&'
        'address=$address&'
        'order_status_id=$orderStatusId&'
        'have_a_card_gift=$haveACardGift&'
        'delivery_time=$deliveryTime&'
        'payment_method=$paymentMethod',
      );

      final orderResponse = await http.post(orderUrl);

      if (orderResponse.statusCode == 200) {
        final orderData = json.decode(orderResponse.body);
        if (orderData['status'] == true) {
          final orderId = orderData['data']['id'].toString();

          // 3. Create gift card if applicable
          if (haveACardGift == 'yes' && giftMessage != null) {
            final giftCardUrl = Uri.parse(
              '${ServerConfig.createGiftCard}?'
              'order_id=$orderId&'
              'message=$giftMessage',
            );
            final giftCardResponse = await http.post(giftCardUrl);

            if (giftCardResponse.statusCode != 200) {
              // We might still consider the order successful but log the gift card failure
              // For now, let's just proceed
            }
          }

          // Save last used address and city
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('last_city', cityId);
          await prefs.setString(
            'last_city_name',
            cityId,
          ); // In this app cityId is typed text
          await prefs.setString('last_address', address);
          await prefs.setString('phone', phone);

          // Save active order ID for tracking
          await prefs.setString('active_order_id', orderId);

          state = state.copyWith(
            isLoading: false,
            isSuccess: true,
            activeOrderId: orderId,
          );
        } else {
          state = state.copyWith(
            isLoading: false,
            error: orderData['msg'] ?? 'Failed to create order',
          );
        }
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Order placement failed: ${orderResponse.statusCode}',
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, OrderState>((ref) {
  return OrderNotifier();
});
