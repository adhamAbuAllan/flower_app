import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../controllers/providers/product_provider.dart';
import '../../helper/app_colors.dart';
import 'product_card.dart';
import 'product_details_screen.dart';

class ProductsScreen extends ConsumerWidget {
  final int occasionId;
  final String occasionName;

  const ProductsScreen({
    super.key,
    required this.occasionId,
    required this.occasionName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the provider specific to this occasionId
    final productState = ref.watch(productsProvider(occasionId));

    return Scaffold(
      appBar: AppBar(
        title: Text(occasionName), // Optional: Show occasion name in title
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text(
                'مثالي لك',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: productState.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : productState.error != null
                    ? Center(child: Text('Error: ${productState.error}'))
                    : productState.products.isEmpty
                    ? const Center(child: Text('لا توجد منتجات لهذه المناسبة'))
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2, // 2 items per row
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio:
                                  0.8, // Adjust based on card height
                            ),
                        itemCount: productState.products.length,
                        itemBuilder: (context, index) {
                          final product = productState.products[index];
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ProductDetailsScreen(product: product),
                                ),
                              );
                            },
                            child: ProductCard(product: product),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
