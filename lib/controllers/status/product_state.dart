import '../../api/product_model.dart';

class ProductState {
  final bool isLoading;
  final List<Product> products;
  final String? error;

  ProductState({required this.isLoading, required this.products, this.error});

  factory ProductState.initial() {
    return ProductState(isLoading: false, products: [], error: null);
  }

  ProductState copyWith({
    bool? isLoading,
    List<Product>? products,
    String? error,
  }) {
    return ProductState(
      isLoading: isLoading ?? this.isLoading,
      products: products ?? this.products,
      error: error,
    );
  }
}
