import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../controllers/providers/occasion_provider.dart';
import '../../helper/app_colors.dart';
import 'occasion_card.dart';
import 'products_screen.dart';

class OccasionsScreen extends ConsumerWidget {
  const OccasionsScreen({super.key});

  IconData _getIconForOccasion(String name) {
    if (name.contains('عيد ميلاد')) return LucideIcons.cake;
    if (name.contains('زيارة')) return LucideIcons.home;
    if (name.contains('عيد الأم')) return LucideIcons.heart;
    if (name.contains('فلانتين')) return LucideIcons.heartHandshake;
    if (name.contains('ساعدني')) return LucideIcons.sparkles;
    if (name.contains('خاصة')) return LucideIcons.star;
    return LucideIcons.gift;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final occasionState = ref.watch(occasionProvider);

    return Scaffold(
      appBar: AppBar(
        // Typically there is no title in the provided design for this screen,
        // but adding a back button is standard.
        // The AppBar automatically handles the back button and RTL direction.
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'ما هي المناسبة؟',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'سنجد لك الهدية المثالية',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: AppColors.secondaryText),
              ),
              const SizedBox(height: 40),
              Expanded(
                child: occasionState.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : occasionState.error != null
                    ? Center(child: Text('Error: ${occasionState.error}'))
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 1.3,
                            ),
                        itemCount: occasionState.occasions.length,
                        itemBuilder: (context, index) {
                          final occasion = occasionState.occasions[index];
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductsScreen(
                                    occasionId: occasion.id,
                                    occasionName: occasion.name,
                                  ),
                                ),
                              );
                            },
                            child: OccasionCard(
                              title: occasion.name,
                              icon: _getIconForOccasion(occasion.name),
                            ),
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
