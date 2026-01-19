import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'occasions_screen.dart';
import '../../helper/app_colors.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Logo Placeholder
              const Icon(
                LucideIcons.sparkles,
                size: 80,
                color: AppColors.primary,
              ),

              const SizedBox(height: 24),

              // Title
              Text(
                'بتالياً',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // Subtitle
              Text(
                'هدية أنيقة في دقائق',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: AppColors.secondaryText),
              ),

              const Spacer(flex: 3),

              // Button
              Padding(
                padding: const EdgeInsets.only(bottom: 44.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OccasionsScreen(),
                      ),
                    );
                  },

                  child: const Text('ابدأ الطلب'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
