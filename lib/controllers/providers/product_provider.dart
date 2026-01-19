import 'dart:convert';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import '../../api/product_model.dart';
import '../../api/api_constants.dart';
import '../status/product_state.dart';

class ProductNotifier extends StateNotifier<ProductState> {
  final int occasionId;

  ProductNotifier(this.occasionId) : super(ProductState.initial()) {
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await http.get(
        Uri.parse('${ServerConfig.getProductsByOccasion}/$occasionId'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true) {
          final List<dynamic> productsJson = data['data']['products'];
          final List<Product> products = productsJson
              .map((json) => Product.fromJson(json))
              .toList();

          state = state.copyWith(isLoading: false, products: products);
        } else {
          state = state.copyWith(
            isLoading: false,
            error: data['msg'] ?? 'Failed to load products',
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

final productsProvider =
    StateNotifierProvider.family<ProductNotifier, ProductState, int>((
      ref,
      occasionId,
    ) {
      return ProductNotifier(occasionId);
    });
