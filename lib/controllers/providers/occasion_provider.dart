import 'dart:convert';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import '../../api/occasion_model.dart';
import '../../api/api_constants.dart';
import '../status/occasion_state.dart';

class OccasionNotifier extends StateNotifier<OccasionState> {
  OccasionNotifier() : super(OccasionState.initial()) {
    fetchOccasions();
  }

  Future<void> fetchOccasions() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await http.get(Uri.parse(ServerConfig.getOccasions));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true) {
          final List<dynamic> occasionsJson = data['data'];
          final List<Occasion> occasions = occasionsJson
              .map((json) => Occasion.fromJson(json))
              .toList();

          state = state.copyWith(isLoading: false, occasions: occasions);
        } else {
          state = state.copyWith(
            isLoading: false,
            error: data['msg'] ?? 'Failed to load data',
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
}

final occasionProvider = StateNotifierProvider<OccasionNotifier, OccasionState>(
  (ref) {
    return OccasionNotifier();
  },
);
