import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../status/delivery_details_state.dart';

class DeliveryDetailsNotifier extends StateNotifier<DeliveryDetailsState> {
  DeliveryDetailsNotifier() : super(DeliveryDetailsState()) {
    loadPersistedData();
  }

  Future<void> loadPersistedData() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('phone') ?? '';
    final city =
        prefs.getString('last_city_name') ?? ''; // We'll save the name too
    final address = prefs.getString('last_address') ?? '';

    state = state.copyWith(phone: phone, city: city, address: address);
  }

  void updateName(String value) => state = state.copyWith(name: value);
  void updatePhone(String value) => state = state.copyWith(phone: value);
  void updateCity(String value) => state = state.copyWith(city: value);
  void updateAddress(String value) => state = state.copyWith(address: value);
  void updateDeliveryTimeLabel(String value) =>
      state = state.copyWith(deliveryTimeLabel: value);
  void updateSelectedDate(DateTime? date) {
    if (date == null) {
      state = state.copyWith(clearDate: true);
    } else {
      state = state.copyWith(selectedDate: date);
    }
  }

  void clear() => state = DeliveryDetailsState();
}

final deliveryDetailsProvider =
    StateNotifierProvider<DeliveryDetailsNotifier, DeliveryDetailsState>((ref) {
      return DeliveryDetailsNotifier();
    });
