import '../../api/occasion_model.dart';

class OccasionState {
  final bool isLoading;
  final List<Occasion> occasions;
  final String? error;

  OccasionState({required this.isLoading, required this.occasions, this.error});

  factory OccasionState.initial() {
    return OccasionState(isLoading: false, occasions: [], error: null);
  }

  OccasionState copyWith({
    bool? isLoading,
    List<Occasion>? occasions,
    String? error,
  }) {
    return OccasionState(
      isLoading: isLoading ?? this.isLoading,
      occasions: occasions ?? this.occasions,
      error: error,
    );
  }
}
