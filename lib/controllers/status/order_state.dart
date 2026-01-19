class OrderState {
  final bool isLoading;
  final String? userId;
  final String? activeOrderId;
  final String? error;
  final bool isSuccess;

  OrderState({
    required this.isLoading,
    this.userId,
    this.activeOrderId,
    this.error,
    this.isSuccess = false,
  });

  factory OrderState.initial() {
    return OrderState(
      isLoading: false,
      userId: null,
      activeOrderId: null,
      error: null,
      isSuccess: false,
    );
  }

  OrderState copyWith({
    bool? isLoading,
    String? userId,
    String? activeOrderId,
    String? error,
    bool? isSuccess,
  }) {
    return OrderState(
      isLoading: isLoading ?? this.isLoading,
      userId: userId ?? this.userId,
      activeOrderId: activeOrderId ?? this.activeOrderId,
      error: error,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}
