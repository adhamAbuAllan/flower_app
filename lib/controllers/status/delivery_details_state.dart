class DeliveryDetailsState {
  final String name;
  final String phone;
  final String city;
  final String address;
  final String deliveryTimeLabel;
  final DateTime? selectedDate;

  DeliveryDetailsState({
    this.name = '',
    this.phone = '',
    this.city = '',
    this.address = '',
    this.deliveryTimeLabel = 'في أقرب وقت ممكن',
    this.selectedDate,
  });

  DeliveryDetailsState copyWith({
    String? name,
    String? phone,
    String? city,
    String? address,
    String? deliveryTimeLabel,
    DateTime? selectedDate,
    bool clearDate = false,
  }) {
    return DeliveryDetailsState(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      address: address ?? this.address,
      deliveryTimeLabel: deliveryTimeLabel ?? this.deliveryTimeLabel,
      selectedDate: clearDate ? null : (selectedDate ?? this.selectedDate),
    );
  }
}
