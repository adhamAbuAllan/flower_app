class OrderTrackingState {
  final String? orderId;
  final int statusId;
  final String statusText;
  final bool isLoading;
  final String? error;

  OrderTrackingState({
    this.orderId,
    this.statusId = 0,
    this.statusText = '',
    this.isLoading = false,
    this.error,
  });

  OrderTrackingState copyWith({
    String? orderId,
    int? statusId,
    String? statusText,
    bool? isLoading,
    String? error,
  }) {
    return OrderTrackingState(
      orderId: orderId ?? this.orderId,
      statusId: statusId ?? this.statusId,
      statusText: statusText ?? this.statusText,
      isLoading: isLoading ?? this.isLoading,
      error: error, // Allow clearing error
    );
  }
}
